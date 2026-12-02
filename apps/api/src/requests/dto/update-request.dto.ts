import { ApiProperty } from '@nestjs/swagger';
import { IsIn, IsISO8601, IsUUID, ValidateIf } from 'class-validator';
import { REQUEST_PRIORITIES, type RequestPriority } from '../request-lists.js';

/**
 * What a manager changes on a request. Every field optional; a field left
 * out stays as it is.
 *
 * Not `PartialType(CreateRequestDto)`, as properties do: the fields a
 * resident fills in when filing (where, what, the text) are theirs, and the
 * fields here are the office's. The status is in neither: it moves only by
 * events, through POST /requests/:id/events or as a side effect of an
 * assignment here.
 *
 * `ValidateIf` rather than `IsOptional`: `IsOptional` lets `null` through as
 * well, and for `priority` a null is not "leave it", it is a value the column
 * refuses.
 */
export class UpdateRequestDto {
  /**
   * A technician of the caller's organization, or `null` to take the
   * technician off. Putting one on an `open` request makes it `assigned`;
   * handing an `in_progress` one to somebody else makes it `assigned` again;
   * taking the technician off makes it `open`. Refused on a closed request.
   */
  @ApiProperty({ type: String, format: 'uuid', nullable: true, required: false })
  @ValidateIf((dto: UpdateRequestDto) => dto.assignedToId !== null && dto.assignedToId !== undefined)
  @IsUUID()
  assignedToId?: string | null;

  @ApiProperty({ enum: REQUEST_PRIORITIES, required: false })
  @ValidateIf((dto: UpdateRequestDto) => dto.priority !== undefined)
  @IsIn(REQUEST_PRIORITIES)
  priority?: RequestPriority;

  /**
   * When it should be done, set by hand, or `null` for no date. Not derived
   * from the priority (decided 02.12.2026): that would be a rule like
   * "urgent means four hours", and nothing tells us what the hours are.
   */
  @ApiProperty({ type: String, format: 'date-time', nullable: true, required: false })
  @ValidateIf((dto: UpdateRequestDto) => dto.dueAt !== null && dto.dueAt !== undefined)
  @IsISO8601({ strict: true })
  dueAt?: string | null;
}
