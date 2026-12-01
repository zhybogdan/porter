import { ApiProperty } from '@nestjs/swagger';
import { Transform } from 'class-transformer';
import { IsIn, IsNotEmpty, IsOptional, IsString, IsUUID, MaxLength } from 'class-validator';
import { CursorPageQueryDto } from '../../common/pagination/cursor-page.dto.js';
import { REQUEST_STATUSES, type RequestStatus } from '../request-transitions.js';

/**
 * The filters of the request list. Each one narrows what the caller may see
 * already; none of them widens it. A technician asking for another
 * technician's requests gets an empty page, not that technician's work.
 */
export class ListRequestsQueryDto extends CursorPageQueryDto {
  /**
   * One status or several: `?status=open&status=assigned`. A list from the
   * start, so a kanban column for "not started yet" needs no second call,
   * and so the parameter never has to change type later.
   */
  @ApiProperty({ enum: REQUEST_STATUSES, isArray: true, required: false })
  @IsOptional()
  // A query string gives one value as a string and repeated ones as an
  // array. Always an array from here on, so the validator and the service
  // see one shape.
  @Transform(({ value }: { value: unknown }): unknown[] => (Array.isArray(value) ? (value as unknown[]) : [value]))
  @IsIn(REQUEST_STATUSES, { each: true })
  status?: RequestStatus[];

  /** Only requests assigned to this user. */
  @IsOptional()
  @IsUUID()
  assignee?: string;

  /** Only requests in this building. */
  @IsOptional()
  @IsUUID()
  property?: string;

  /**
   * Words to find in the title or the description, any case. Taken
   * literally: `%` and `_` match themselves, not "anything".
   */
  @IsOptional()
  @Transform(({ value }: { value: unknown }) => (typeof value === 'string' ? value.trim() : value))
  @IsString()
  @IsNotEmpty()
  @MaxLength(200)
  q?: string;
}
