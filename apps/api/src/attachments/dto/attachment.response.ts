import { ApiProperty } from '@nestjs/swagger';
import { ATTACHMENT_STATUSES, ATTACHMENT_TYPES, type AttachmentStatus } from '../attachment-rules.js';

/**
 * A file of a request. No storage key: where the object lies is the
 * server's business, and the client reaches it only through a link.
 */
export class Attachment {
  id!: string;
  requestId!: string;

  @ApiProperty({ type: String, format: 'uuid', nullable: true })
  requestEventId!: string | null;

  uploadedById!: string;

  /** `pending` until the upload is confirmed; only a confirmed file can be viewed. */
  @ApiProperty({ enum: ATTACHMENT_STATUSES })
  status!: AttachmentStatus;

  @ApiProperty({ enum: ATTACHMENT_TYPES })
  mime!: string;

  sizeBytes!: number;
  createdAt!: Date;

  @ApiProperty({ type: Date, nullable: true })
  confirmedAt!: Date | null;
}

/** How to put the file into the storage. */
export class UploadInstructions {
  /** Signed: no credentials of ours travel with it, and it works once per object. */
  url!: string;

  @ApiProperty({ enum: ['PUT'] })
  method!: 'PUT';

  /**
   * Headers the upload must carry exactly as given. They are part of the
   * signature: another type or size and the storage refuses the file.
   */
  @ApiProperty({ type: 'object', additionalProperties: { type: 'string' } })
  headers!: Record<string, string>;

  expiresAt!: Date;
}

/** The pending attachment and where to upload it. */
export class PresignedUpload {
  attachment!: Attachment;
  upload!: UploadInstructions;
}

/** A temporary link to read a file. */
export class AttachmentLink {
  url!: string;
  expiresAt!: Date;
}
