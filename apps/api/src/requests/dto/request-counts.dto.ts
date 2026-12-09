import { IsOptional, IsUUID } from 'class-validator';

/** Which requests the counters count. Without it, the whole organization. */
export class RequestCountsQueryDto {
  /** Only requests in this building: the console's house filter. */
  @IsOptional()
  @IsUUID()
  property?: string;
}

/**
 * What needs a manager's eye right now. Every number counts only requests
 * still in work (`open`, `assigned`, `in_progress`); a closed or cancelled
 * request is never overdue, unassigned or urgent. One request may be in
 * several numbers at once, so they do not add up to `active`.
 */
export class RequestCounts {
  /** Requests still in work. */
  active!: number;

  /** Still in work, and `dueAt` has passed. */
  overdue!: number;

  /** Still in work, and nobody is assigned. */
  unassigned!: number;

  /** Still in work, with priority `urgent`. */
  urgent!: number;
}
