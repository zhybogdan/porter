import { Inject, Injectable, NotFoundException, UnprocessableEntityException } from '@nestjs/common';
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
import type { ListRequestsQueryDto } from './dto/list-requests.dto.js';
import type {
  MaintenanceRequest,
  MaintenanceRequestSummary,
} from './dto/maintenance-request.response.js';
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
      note: true,
      occurredAt: true,
      receivedAt: true,
    },
    orderBy: [{ occurredAt: 'asc' }, { id: 'asc' }],
  },
} as const satisfies Prisma.RequestSelect;

type Row = Prisma.RequestGetPayload<{ select: typeof VISIBLE }>;
type SummaryRow = Prisma.RequestGetPayload<{ select: typeof SUMMARY }>;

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
