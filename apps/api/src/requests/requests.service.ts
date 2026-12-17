import {
  ConflictException,
  Inject,
  Injectable,
  NotFoundException,
  PreconditionFailedException,
  UnprocessableEntityException,
} from '@nestjs/common';
import type { AuthenticatedUser } from '../auth/authenticated-request.js';
import {
  afterCursor,
  CURSOR_ORDER,
  type CursorPage,
  DEFAULT_PAGE_SIZE,
  toPage,
} from '../common/pagination/cursor.js';
import { Prisma } from '../generated/prisma/client.js';
import { visibleProperties } from '../properties/property-visibility.js';
import { stamped, TENANT_DB, type TenantDb } from '../prisma/tenant-db.js';
import type { CreateRequestDto } from './dto/create-request.dto.js';
import type { CreateRequestEventDto } from './dto/create-request-event.dto.js';
import type { ListRequestsQueryDto } from './dto/list-requests.dto.js';
import type { RequestCounts, RequestCountsQueryDto } from './dto/request-counts.dto.js';
import type { UpdateRequestDto } from './dto/update-request.dto.js';
import type {
  MaintenanceRequest,
  MaintenanceRequestSummary,
} from './dto/maintenance-request.response.js';
import {
  checkTransition,
  REQUEST_STATUSES,
  type RequestStatus,
  type TransitionRefusal,
} from './request-transitions.js';
import { visibleRequests } from './request-visibility.js';

/** The columns a client is told about. Why a list: `PropertiesService`. */
const SUMMARY = {
  id: true,
  propertyId: true,
  unitId: true,
  locationKind: true,
  category: true,
  title: true,
  description: true,
  status: true,
  priority: true,
  createdById: true,
  assignedToId: true,
  dueAt: true,
  closedAt: true,
  clientRequestId: true,
  createdAt: true,
  updatedAt: true,
} as const satisfies Prisma.RequestSelect;

/** The summary and the history: what `GET /requests/:id` answers with. */
const VISIBLE = {
  ...SUMMARY,
  // Safe to follow: the events' foreign key carries `org_id`, so a request
  // that passed the tenant filter cannot have another company's events.
  events: {
    select: {
      id: true,
      type: true,
      fromStatus: true,
      toStatus: true,
      actorId: true,
      // The name a person reads in the feed (decided with the owner
      // 17.12.2026): the web knows the technicians, but has nowhere to look
      // up a resident or a manager. Safe to follow for the reason above: the
      // actor's foreign key carries `org_id` too.
      actor: { select: { fullName: true, role: true } },
      assigneeId: true,
      note: true,
      occurredAt: true,
      receivedAt: true,
    },
    orderBy: [{ occurredAt: 'asc' }, { id: 'asc' }],
  },
  // The photos the card shows (decided with the owner 17.12.2026). Confirmed
  // only: a pending row is a promise, not a file, and has no link to open.
  attachments: {
    where: { status: 'confirmed' },
    select: {
      id: true,
      requestId: true,
      requestEventId: true,
      uploadedById: true,
      status: true,
      mime: true,
      sizeBytes: true,
      createdAt: true,
      confirmedAt: true,
    },
    orderBy: [{ confirmedAt: 'asc' }, { id: 'asc' }],
  },
} as const satisfies Prisma.RequestSelect;

type Row = Prisma.RequestGetPayload<{ select: typeof VISIBLE }>;
type SummaryRow = Prisma.RequestGetPayload<{ select: typeof SUMMARY }>;

/** What each refusal of `checkTransition` tells a person. The code tells the client. */
const REFUSALS: Record<TransitionRefusal, string> = {
  same_status: 'The request already has this status',
  cancelled_is_final: 'A cancelled request cannot change status; file a new one',
  not_allowed_for_role: 'Your role cannot make this move',
  not_own_request: 'Only the resident who filed the request can do this',
  not_assignee: 'Only the technician assigned to the request can do this',
  no_assignee: 'Assign a technician first',
  reason_required: 'Say why the request is taken back from done',
};

/** Statuses that close a request; `closed_at` is set exactly while in one. */
const CLOSED: ReadonlySet<RequestStatus> = new Set(['done', 'cancelled']);

/** Statuses still in work: every status that does not close a request. */
const ACTIVE_STATUSES = REQUEST_STATUSES.filter((status) => !CLOSED.has(status));

/** What the request looks like to the status check, read just before it. */
interface StatusFacts {
  status: string;
  createdById: string;
  assignedToId: string | null;
}

/** An assignment worked out before the write: who, and where the status goes. */
interface Assignment {
  from: RequestStatus;
  /** The technician put on, or null when taken off. */
  to: string | null;
  /** The status after: `assigned` with a technician, `open` without. */
  status: RequestStatus;
  /** False when the status is already that, e.g. one technician swapped for another. */
  moves: boolean;
}

export interface Created {
  request: MaintenanceRequest;
  /** True when the key was already used: the request is the earlier one. */
  replayed: boolean;
}

@Injectable()
export class RequestsService {
  constructor(@Inject(TENANT_DB) private readonly db: TenantDb) {}

  /**
   * File a request, once per client key.
   *
   * The request and its `created` event are one transaction: a request
   * without its first event would have a history that does not say it was
   * ever opened, and every later status is replayed from that history.
   */
  async create(dto: CreateRequestDto, user: AuthenticatedUser): Promise<Created> {
    // A retry is answered before anything is checked again. The caller filed
    // this request when the checks passed; a resident who moved out since
    // still gets back what they created, rather than a refusal that would
    // make their phone think the request was never sent.
    const earlier = await this.byKey(dto.clientRequestId, user);
    if (earlier) {
      return { request: earlier, replayed: true };
    }

    await this.requirePlace(dto, user);

    try {
      const id = await this.db.$transaction(async (tx) => {
        const now = new Date();

        const created = await tx.request.create({
          data: stamped<Prisma.RequestUncheckedCreateInput>({
            propertyId: dto.propertyId,
            unitId: dto.unitId ?? null,
            locationKind: dto.locationKind,
            category: dto.category,
            title: dto.title,
            description: dto.description ?? null,
            createdById: user.id,
            clientRequestId: dto.clientRequestId,
            createdAt: now,
            updatedAt: now,
          }),
          select: { id: true },
        });

        await tx.requestEvent.create({
          data: stamped<Prisma.RequestEventUncheckedCreateInput>({
            requestId: created.id,
            actorId: user.id,
            type: 'created',
            toStatus: 'open',
            // Written by the server, so the server's clock on both. A phone
            // filing offline on week 5 sends its own `occurredAt`.
            occurredAt: now,
            receivedAt: now,
          }),
        });

        return created.id;
      });

      return { request: await this.byId(id, user), replayed: false };
    } catch (error) {
      // Two sends with one key at the same moment both pass `byKey` above,
      // and the unique index on (created_by, client_request_id) lets exactly
      // one insert through. The other lands here, after the winner has
      // committed, and is answered with the winner's request.
      if (isUniqueViolation(error)) {
        const winner = await this.byKey(dto.clientRequestId, user);
        if (winner) {
          return { request: winner, replayed: true };
        }
      }

      throw error;
    }
  }

  /**
   * The requests this caller may see, newest first, narrowed by the filters.
   *
   * Every condition goes into one `AND` rather than being spread into one
   * object. Visibility, the cursor and the text search each bring their own
   * `OR`, and in a spread the last `OR` silently replaces the others: a
   * technician's "assigned to me or filed by me" would vanish the moment a
   * second page is asked for.
   */
  async list(
    { cursor, limit = DEFAULT_PAGE_SIZE, status, assignee, property, q }: ListRequestsQueryDto,
    user: AuthenticatedUser,
  ): Promise<CursorPage<MaintenanceRequestSummary>> {
    const rows = await this.db.request.findMany({
      where: {
        AND: [
          // First, and never optional: the filters below can only take
          // requests away from this set, never add to it.
          visibleRequests(user),
          afterCursor(cursor),
          status ? { status: { in: status } } : {},
          assignee ? { assignedToId: assignee } : {},
          property ? { propertyId: property } : {},
          q ? textSearch(q) : {},
        ],
      },
      // By `created_at`, which never changes once written. Sorting by
      // `updated_at` would let a request edited between two pages jump over
      // the cursor: read twice, or not at all.
      orderBy: [...CURSOR_ORDER],
      take: limit + 1,
      select: SUMMARY,
    });

    return toPage(rows.map(toSummary), limit);
  }

  /**
   * The console's counters, counted by the database: the list is paged, so
   * a count taken from what the browser holds would be a count of one page.
   *
   * Four queries, not one: each is a plain `count` the tenant extension
   * scopes by itself, where a single `GROUP BY` would be raw SQL carrying
   * `org_id` by hand. They are not one snapshot -- a request closed between
   * two of them is in one number and not the next. For a counter refreshed
   * on every visit that is acceptable; a report would need a transaction.
   */
  async counts({ property }: RequestCountsQueryDto, user: AuthenticatedUser): Promise<RequestCounts> {
    const active: Prisma.RequestWhereInput = {
      AND: [
        visibleRequests(user),
        { status: { in: ACTIVE_STATUSES } },
        property ? { propertyId: property } : {},
      ],
    };
    const count = (narrowing: Prisma.RequestWhereInput) =>
      this.db.request.count({ where: { AND: [active, narrowing] } });

    const [all, overdue, unassigned, urgent] = await Promise.all([
      count({}),
      count({ dueAt: { lt: new Date() } }),
      count({ assignedToId: null }),
      count({ priority: 'urgent' }),
    ]);

    return { active: all, overdue, unassigned, urgent };
  }

  /**
   * Write one event: a status change or a comment. Safe to retry, by
   * `clientEventId`, as `create` is by `clientRequestId`.
   *
   * A status change is a read, a check, and a write that holds only if the
   * read is still true. The rule is checked against the status read here;
   * the update then says "from that status", so if another change landed in
   * between, it matches no row and this one is refused instead of being
   * applied on top of a status it was never checked against.
   */
  async addEvent(
    requestId: string,
    dto: CreateRequestEventDto,
    user: AuthenticatedUser,
  ): Promise<Created> {
    const earlier = await this.eventByKey(dto.clientEventId, user);
    if (earlier) {
      return this.replay(earlier, requestId, user);
    }

    const current = await this.db.request.findFirst({
      where: { id: requestId, ...visibleRequests(user) },
      select: { status: true, createdById: true, assignedToId: true },
    });

    if (!current) {
      throw new NotFoundException({ detail: 'Request not found' });
    }

    // An empty or all-space note is no note: `trimmed` has already made it ''.
    const note = dto.note === '' ? undefined : dto.note;

    try {
      if (dto.type === 'comment') {
        await this.comment(requestId, note, dto, user);
      } else {
        await this.changeStatus(requestId, current, note, dto, user);
      }
    } catch (error) {
      // The same key sent twice at once: both missed `eventByKey`, and the
      // unique index let one through. Answer the other with the winner's.
      if (isUniqueViolation(error)) {
        const winner = await this.eventByKey(dto.clientEventId, user);
        if (winner) {
          return this.replay(winner, requestId, user);
        }
      }

      throw error;
    }

    return { request: await this.byId(requestId, user), replayed: false };
  }

  private async comment(
    requestId: string,
    note: string | undefined,
    dto: CreateRequestEventDto,
    user: AuthenticatedUser,
  ): Promise<void> {
    if (dto.toStatus !== undefined) {
      throw fieldError('toStatus', 'is only for type status_changed');
    }
    if (note === undefined) {
      throw fieldError('note', 'is required on a comment');
    }

    // The request row does not change, so neither does `updated_at`: the
    // ETag is the version of what PATCH edits, and a resident's comment
    // should not make the manager's open edit form stale.
    await this.db.requestEvent.create({
      data: eventData(requestId, dto, user, { type: 'comment', note }),
    });
  }

  private async changeStatus(
    requestId: string,
    current: StatusFacts,
    note: string | undefined,
    dto: CreateRequestEventDto,
    user: AuthenticatedUser,
  ): Promise<void> {
    const to = dto.toStatus;
    if (to === undefined) {
      throw fieldError('toStatus', 'is required on type status_changed');
    }

    // The CHECK on `requests.status` is what makes this cast true.
    const from = current.status as RequestStatus;

    const verdict = checkTransition({
      role: user.role,
      from,
      to,
      actorCreatedRequest: current.createdById === user.id,
      actorIsAssignee: current.assignedToId === user.id,
      hasAssignee: current.assignedToId !== null,
      note,
    });

    if (!verdict.allowed) {
      // 409, not 403, even for "your role cannot": the same move may be
      // allowed from another status, so the refusal is about the request's
      // state as much as about the caller, and the code says which.
      throw new ConflictException({ detail: REFUSALS[verdict.reason], code: verdict.reason });
    }

    await this.db.$transaction(async (tx) => {
      const now = new Date();

      // The cashier: the row changes only if it still says `from`. Two moves
      // that read the same status both get here; the database lets one
      // update touch the row at a time, the first one changes the status,
      // and the second one's `where` then matches nothing.
      const { count } = await tx.request.updateMany({
        where: { id: requestId, status: from },
        data: {
          status: to,
          closedAt: CLOSED.has(to) ? now : null,
          updatedAt: now,
        },
      });

      if (count === 0) {
        // Thrown inside the transaction, so nothing of this move stays.
        throw new ConflictException({
          detail: 'The request changed status since it was read; read it again',
          code: 'status_changed',
        });
      }

      await tx.requestEvent.create({
        data: eventData(requestId, dto, user, {
          type: 'status_changed',
          fromStatus: from,
          toStatus: to,
          note: note ?? null,
        }),
      });
    });
  }

  /**
   * Change what the office decides: who does the work, how urgent it is, by
   * when. Managers only; the controller says so.
   *
   * Priority and date are plain fields. The technician is a fact the history
   * keeps: an assignment writes an `assigned` event, and moves the status
   * with it in the same transaction (decided 02.12.2026), so the manager
   * never has to assign and then, separately, mark the request assigned.
   *
   * The whole write holds only on the version the caller read, as on
   * properties: `If-Match`, checked by the database while it writes.
   */
  async update(
    requestId: string,
    dto: UpdateRequestDto,
    versions: Date[],
    user: AuthenticatedUser,
  ): Promise<MaintenanceRequest> {
    if (Object.values(dto).every((value) => value === undefined)) {
      // Not a harmless no-op, for the reason `PropertiesService.update` gives.
      throw new UnprocessableEntityException({ detail: 'Send at least one field to change' });
    }

    const current = await this.db.request.findFirst({
      where: { id: requestId, ...visibleRequests(user) },
      select: { status: true, assignedToId: true },
    });

    if (!current) {
      throw new NotFoundException({ detail: 'Request not found' });
    }

    // Naming the technician already there changes nothing and writes no
    // event: a form that sends every field back must not fill the history
    // with assignments that did not happen.
    const assignment =
      dto.assignedToId !== undefined && dto.assignedToId !== current.assignedToId
        ? await this.planAssignment(current, dto.assignedToId, user)
        : null;

    await this.db.$transaction(async (tx) => {
      const now = new Date();

      const { count } = await tx.request.updateMany({
        where: {
          id: requestId,
          updatedAt: { in: versions },
          // The status the assignment was planned from. Any status change
          // moves `updated_at` too, so the version alone would catch it;
          // said here as well, so the rule the plan was checked against is
          // the rule the write holds to, whatever else changes later.
          ...(assignment ? { status: assignment.from } : {}),
        },
        data: {
          ...(dto.priority !== undefined ? { priority: dto.priority } : {}),
          ...(dto.dueAt !== undefined
            ? { dueAt: dto.dueAt === null ? null : new Date(dto.dueAt) }
            : {}),
          ...(assignment ? { assignedToId: assignment.to, status: assignment.status } : {}),
          updatedAt: now,
        },
      });

      if (count === 0) {
        // The row was there a moment ago and no endpoint deletes requests,
        // so it is the version that no longer matches. Thrown inside the
        // transaction, so no event of this change stays.
        throw new PreconditionFailedException({
          detail: 'The request changed since the ETag you sent; read it again and retry',
        });
      }

      if (assignment) {
        await tx.requestEvent.create({
          data: stamped<Prisma.RequestEventUncheckedCreateInput>({
            requestId,
            actorId: user.id,
            type: 'assigned',
            assigneeId: assignment.to,
            // Both or neither, as the CHECK in migration
            // 20261202104226_request_event_assignee requires.
            fromStatus: assignment.moves ? assignment.from : null,
            toStatus: assignment.moves ? assignment.status : null,
            // From the web, online: the server's clock is the moment.
            occurredAt: now,
            receivedAt: now,
          }),
        });
      }
    });

    return this.byId(requestId, user);
  }

  /**
   * What an assignment does to the status, checked before anything is
   * written. A technician on means `assigned`, nobody on means `open`; the
   * move between the two goes through `checkTransition` like any other, so
   * the rule of who may move what lives in one place.
   */
  private async planAssignment(
    current: Pick<StatusFacts, 'status' | 'assignedToId'>,
    to: string | null,
    user: AuthenticatedUser,
  ): Promise<Assignment> {
    // The CHECK on `requests.status` is what makes this cast true.
    const from = current.status as RequestStatus;

    if (CLOSED.has(from)) {
      // The history of a finished request says who finished it. Reassigning
      // it afterwards would make that the name of somebody who never came.
      throw new ConflictException({
        detail: 'A done or cancelled request keeps its technician',
        code: 'request_closed',
      });
    }

    if (to !== null) {
      // The tenant scope narrows this to the caller's company, so a
      // technician of another one is simply not found. The composite key on
      // `assigned_to` would refuse them too, but as a 500.
      const technician = await this.db.user.findFirst({
        where: { id: to, role: 'technician' },
        select: { id: true },
      });

      if (!technician) {
        throw fieldError('assignedToId', 'must name a technician of your organization');
      }
    }

    const status: RequestStatus = to === null ? 'open' : 'assigned';
    const moves = from !== status;

    if (moves) {
      const verdict = checkTransition({
        role: user.role,
        from,
        to: status,
        actorCreatedRequest: false,
        actorIsAssignee: false,
        hasAssignee: to !== null,
      });

      if (!verdict.allowed) {
        throw new ConflictException({ detail: REFUSALS[verdict.reason], code: verdict.reason });
      }
    }

    return { from, to, status, moves };
  }

  private eventByKey(
    clientEventId: string,
    user: AuthenticatedUser,
  ): Promise<{ requestId: string } | null> {
    // By actor as well as key, for the reason `byKey` gives.
    return this.db.requestEvent.findFirst({
      where: { actorId: user.id, clientEventId },
      select: { requestId: true },
    });
  }

  /** The answer to a key already used: the request as it is now. */
  private async replay(
    earlier: { requestId: string },
    requestId: string,
    user: AuthenticatedUser,
  ): Promise<Created> {
    if (earlier.requestId !== requestId) {
      // A client bug, not a retry: one key, two requests. Answering with the
      // other request would put it on the wrong screen.
      throw fieldError('clientEventId', 'was already used for another request');
    }

    return { request: await this.byId(requestId, user), replayed: true };
  }

  /** One request, if the caller may see it; 404 otherwise. */
  async byId(id: string, user: AuthenticatedUser): Promise<MaintenanceRequest> {
    const row = await this.db.request.findFirst({
      where: { id, ...visibleRequests(user) },
      select: VISIBLE,
    });

    if (!row) {
      // Another company's, a neighbour's, or nobody's: one answer, for the
      // reason `PropertiesService.byId` gives.
      throw new NotFoundException({ detail: 'Request not found' });
    }

    return toResponse(row);
  }

  private async byKey(
    clientRequestId: string,
    user: AuthenticatedUser,
  ): Promise<MaintenanceRequest | null> {
    // By author as well as key: decided with the owner 30.11.2026, so one
    // client's key never finds another's request.
    const row = await this.db.request.findFirst({
      where: { createdById: user.id, clientRequestId },
      select: VISIBLE,
    });

    return row ? toResponse(row) : null;
  }

  /**
   * 422 unless the building and the unit are ones this caller may file in.
   * Body fields, not the path, hence 422 and not 404: the line
   * `ResidenciesService.moveIn` draws.
   */
  private async requirePlace(dto: CreateRequestDto, user: AuthenticatedUser): Promise<void> {
    // The database refuses both of these too, by CHECK. Asked here first so
    // the answer names the field instead of being a 500.
    if (dto.locationKind === 'unit' && dto.unitId === undefined) {
      throw fieldError('unitId', 'is required when locationKind is unit');
    }

    if (dto.locationKind !== 'unit' && dto.unitId !== undefined) {
      throw fieldError('unitId', 'is only for locationKind unit');
    }

    // A resident: a building they live in now. Staff: any of the company's.
    const property = await this.db.property.findFirst({
      where: { id: dto.propertyId, ...visibleProperties(user) },
      select: { id: true },
    });

    if (!property) {
      // No such building, another company's, or one this resident does not
      // live in: one sentence, so the field cannot be used to probe.
      throw fieldError('propertyId', 'must name a building you can file a request in');
    }

    if (dto.unitId === undefined) {
      return;
    }

    const unit = await this.db.unit.findFirst({
      where: {
        id: dto.unitId,
        propertyId: dto.propertyId,
        // A resident files for a flat they live in now, not the neighbour's
        // (the debt of step 21: with two flats, the body names which).
        ...(user.role === 'resident'
          ? { residencies: { some: { userId: user.id, movedOutAt: null } } }
          : {}),
      },
      select: { id: true },
    });

    if (!unit) {
      throw fieldError('unitId', 'must name a unit of that building you can file a request for');
    }
  }
}

function fieldError(field: string, message: string): UnprocessableEntityException {
  return new UnprocessableEntityException({
    detail: 'Request validation failed',
    errors: [{ field, message }],
  });
}

/**
 * Title or description containing `q`, any case, taken literally.
 *
 * Postgres `ILIKE` reads `%` as "any run of characters" and `_` as "any one
 * character", and Prisma passes `contains` through without escaping them.
 * Unescaped, a search for `100%` would also find "1000 litres", and a search
 * for `%` alone would find everything. A backslash in front makes each one
 * mean itself; the backslash is escaped first so it cannot escape anything
 * the user did not type.
 */
function textSearch(q: string): Prisma.RequestWhereInput {
  const literal = q.replace(/[\\%_]/g, (character) => `\\${character}`);

  return {
    OR: [
      { title: { contains: literal, mode: 'insensitive' } },
      { description: { contains: literal, mode: 'insensitive' } },
    ],
  };
}

/** An event written by a client: its key, and the server's clock for now. */
function eventData(
  requestId: string,
  dto: CreateRequestEventDto,
  user: AuthenticatedUser,
  event: Pick<
    Prisma.RequestEventUncheckedCreateInput,
    'type' | 'fromStatus' | 'toStatus' | 'note'
  >,
): Prisma.RequestEventUncheckedCreateInput {
  const now = new Date();

  return stamped<Prisma.RequestEventUncheckedCreateInput>({
    requestId,
    actorId: user.id,
    clientEventId: dto.clientEventId,
    ...event,
    // A phone's own `occurredAt` arrives on week 5.
    occurredAt: now,
    receivedAt: now,
  });
}

function isUniqueViolation(error: unknown): boolean {
  return error instanceof Prisma.PrismaClientKnownRequestError && error.code === 'P2002';
}

/**
 * The row as the client sees it. The text columns come back as `string`
 * because that is what Prisma knows of them; the CHECKs in the migration are
 * what makes them one of the listed values, and this is the one place that
 * says so to the compiler.
 */
function toResponse(row: Row): MaintenanceRequest {
  return row as MaintenanceRequest;
}

/** The same, for a row of the list. */
function toSummary(row: SummaryRow): MaintenanceRequestSummary {
  return row as MaintenanceRequestSummary;
}
