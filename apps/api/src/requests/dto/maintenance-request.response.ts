import { ApiProperty } from '@nestjs/swagger';
import { Attachment } from '../../attachments/dto/attachment.response.js';
import { UserRole } from '../../generated/prisma/enums.js';
import { REQUEST_STATUSES, type RequestStatus } from '../request-transitions.js';
import {
  LOCATION_KINDS,
  type LocationKind,
  REQUEST_CATEGORIES,
  REQUEST_EVENT_TYPES,
  REQUEST_PRIORITIES,
  type RequestCategory,
  type RequestEventType,
  type RequestPriority,
} from '../request-lists.js';

/**
 * Who did it, as a person reads it in the feed. The name as it is now, not
 * as it was then: a renamed person is shown by the new name everywhere.
 */
export class RequestEventActor {
  fullName!: string;

  @ApiProperty({ enum: UserRole, enumName: 'UserRole' })
  role!: UserRole;
}

/** One thing that happened to a request. Never changes once written. */
export class MaintenanceRequestEvent {
  id!: string;

  @ApiProperty({ enum: REQUEST_EVENT_TYPES })
  type!: RequestEventType;

  @ApiProperty({ enum: REQUEST_STATUSES, nullable: true, type: String })
  fromStatus!: RequestStatus | null;

  @ApiProperty({ enum: REQUEST_STATUSES, nullable: true, type: String })
  toStatus!: RequestStatus | null;

  actorId!: string;
  actor!: RequestEventActor;

  /**
   * On an `assigned` event: the technician put on, or `null` when the
   * technician was taken off. Always `null` on other events.
   */
  @ApiProperty({ type: String, format: 'uuid', nullable: true })
  assigneeId!: string | null;

  @ApiProperty({ type: String, nullable: true })
  note!: string | null;

  /** When it happened where it happened: on the phone, if it was offline. */
  occurredAt!: Date;

  /** When the server got it. */
  receivedAt!: Date;
}

/**
 * A maintenance request without its history: what a row of the list holds.
 * The history stays out of the list because a page of twenty requests with
 * every comment on each is a page nobody asked for; the card reads it from
 * `GET /requests/:id`.
 *
 * No `orgId`, for the reason `Property` gives.
 */
export class MaintenanceRequestSummary {
  id!: string;
  propertyId!: string;

  @ApiProperty({ type: String, format: 'uuid', nullable: true })
  unitId!: string | null;

  @ApiProperty({ enum: LOCATION_KINDS })
  locationKind!: LocationKind;

  @ApiProperty({ enum: REQUEST_CATEGORIES })
  category!: RequestCategory;

  title!: string;

  @ApiProperty({ type: String, nullable: true })
  description!: string | null;

  /** A copy of where the events have taken it; `events` is the history. */
  @ApiProperty({ enum: REQUEST_STATUSES })
  status!: RequestStatus;

  @ApiProperty({ enum: REQUEST_PRIORITIES })
  priority!: RequestPriority;

  createdById!: string;

  @ApiProperty({ type: String, format: 'uuid', nullable: true })
  assignedToId!: string | null;

  @ApiProperty({ type: Date, nullable: true })
  dueAt!: Date | null;

  /** Set while the request is `done` or `cancelled`. */
  @ApiProperty({ type: Date, nullable: true })
  closedAt!: Date | null;

  /** The key the client sent, so it can match the answer to its queue. */
  clientRequestId!: string;

  createdAt!: Date;

  /** For display. To change the request, send the `ETag` as `If-Match`. */
  updatedAt!: Date;
}

/**
 * A maintenance request with its history. Named so because `Request` is what
 * every HTTP library already calls the thing a client sends.
 */
export class MaintenanceRequest extends MaintenanceRequestSummary {
  /** Oldest first. */
  @ApiProperty({ type: [MaintenanceRequestEvent] })
  events!: MaintenanceRequestEvent[];

  /**
   * Its confirmed files, oldest first. A file still being uploaded is not
   * here. To view one, ask `GET /attachments/:id/url` for a link.
   */
  @ApiProperty({ type: [Attachment] })
  attachments!: Attachment[];
}

/** One page of the request list. `nextCursor` works as on `PropertyPage`. */
export class MaintenanceRequestPage {
  @ApiProperty({ type: [MaintenanceRequestSummary] })
  items!: MaintenanceRequestSummary[];

  @ApiProperty({ type: String, nullable: true })
  nextCursor!: string | null;
}
