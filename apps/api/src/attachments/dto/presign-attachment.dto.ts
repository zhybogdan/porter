import { ApiProperty } from '@nestjs/swagger';
import { IsIn, IsInt, IsOptional, IsUUID, Max, Min } from 'class-validator';
import { ATTACHMENT_TYPES, type AttachmentType, MAX_ATTACHMENT_BYTES } from '../attachment-rules.js';

/**
 * What the client is about to upload. The type and size are a promise: the
 * link is signed for exactly these, and the storage refuses anything else.
 */
export class PresignAttachmentDto {
  /** The request the file belongs to. */
  @IsUUID()
  requestId!: string;

  /** An event of that same request, when the file belongs to one: the photo taken on closing. */
  @IsOptional()
  @IsUUID()
  requestEventId?: string;

  @ApiProperty({ enum: ATTACHMENT_TYPES })
  @IsIn(ATTACHMENT_TYPES)
  mime!: AttachmentType;

  /** The file's exact size in bytes. */
  @ApiProperty({ minimum: 1, maximum: MAX_ATTACHMENT_BYTES })
  @IsInt()
  @Min(1)
  @Max(MAX_ATTACHMENT_BYTES)
  sizeBytes!: number;
}
