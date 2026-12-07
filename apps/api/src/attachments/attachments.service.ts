import { randomUUID } from 'node:crypto';
import {
  ConflictException,
  Inject,
  Injectable,
  NotFoundException,
  UnprocessableEntityException,
} from '@nestjs/common';
import type { AuthenticatedUser } from '../auth/authenticated-request.js';
import type { Prisma } from '../generated/prisma/client.js';
import { stamped, TENANT_DB, type TenantDb } from '../prisma/tenant-db.js';
import { visibleRequests } from '../requests/request-visibility.js';
import { StorageService } from '../storage/storage.service.js';
import {
  type AttachmentStatus,
  UPLOAD_LINK_SECONDS,
  VIEW_LINK_SECONDS,
} from './attachment-rules.js';
import type { Attachment, AttachmentLink, PresignedUpload } from './dto/attachment.response.js';
import type { PresignAttachmentDto } from './dto/presign-attachment.dto.js';

/** The columns a client is told about: everything but the storage key. */
const VISIBLE = {
  id: true,
  requestId: true,
  requestEventId: true,
  uploadedById: true,
  status: true,
  mime: true,
  sizeBytes: true,
  createdAt: true,
  confirmedAt: true,
} as const satisfies Prisma.AttachmentSelect;

type Row = Prisma.AttachmentGetPayload<{ select: typeof VISIBLE }>;

/**
 * Files of requests, in three moves: hand out a signed upload link, confirm
 * the object arrived, hand out a signed link to read it. The bytes never
 * pass through the api; it only decides who may and checks what arrived.
 */
@Injectable()
export class AttachmentsService {
  constructor(
    @Inject(TENANT_DB) private readonly db: TenantDb,
    private readonly storage: StorageService,
  ) {}

  /**
   * A pending attachment and a link to upload it. Anyone who can see the
   * request may attach to it: the resident their photo of the leak, the
   * technician the photo of the fix.
   */
  async presign(dto: PresignAttachmentDto, user: AuthenticatedUser): Promise<PresignedUpload> {
    const request = await this.db.request.findFirst({
      where: { id: dto.requestId, ...visibleRequests(user) },
      select: { id: true },
    });

    if (!request) {
      // 422 and not 404: the path exists, a field of the body is wrong.
      throw fieldError('requestId', 'must name a request you can see');
    }

    if (dto.requestEventId !== undefined) {
      const event = await this.db.requestEvent.findFirst({
        where: { id: dto.requestEventId, requestId: dto.requestId },
        select: { id: true },
      });

      if (!event) {
        // The database would refuse it too, by the composite key; this says
        // which field instead of answering 500.
        throw fieldError('requestEventId', 'must name an event of that request');
      }
    }

    // Made here, never taken from the client. A random tail and no file
    // name: nothing in the key says what is in the picture.
    const storageKey = `${user.orgId}/${dto.requestId}/${randomUUID()}`;

    const row = await this.db.attachment.create({
      data: stamped<Prisma.AttachmentUncheckedCreateInput>({
        requestId: dto.requestId,
        requestEventId: dto.requestEventId ?? null,
        uploadedById: user.id,
        storageKey,
        mime: dto.mime,
        sizeBytes: dto.sizeBytes,
      }),
      select: VISIBLE,
    });

    const signedAt = new Date();
    const url = await this.storage.uploadUrl({
      key: storageKey,
      contentType: dto.mime,
      sizeBytes: dto.sizeBytes,
      expiresInSeconds: UPLOAD_LINK_SECONDS,
      signedAt,
    });

    return {
      attachment: toResponse(row),
      upload: {
        url,
        method: 'PUT',
        headers: { 'Content-Type': dto.mime, 'Content-Length': String(dto.sizeBytes) },
        expiresAt: new Date(signedAt.getTime() + UPLOAD_LINK_SECONDS * 1000),
      },
    };
  }

  /**
   * Believe the upload once the storage shows it. Only the uploader
   * confirms: it is their promise, and nobody else knows whether they kept
   * it. Safe to retry: a confirmed attachment is answered as it is.
   */
  async confirm(id: string, user: AuthenticatedUser): Promise<Attachment> {
    const row = await this.db.attachment.findFirst({
      where: { id, uploadedById: user.id },
      select: { ...VISIBLE, storageKey: true },
    });

    if (!row) {
      // Another company's, another person's, or nobody's: one answer.
      throw new NotFoundException({ detail: 'Attachment not found' });
    }

    if (row.status === 'confirmed') {
      return toResponse(row);
    }

    const object = await this.storage.stat(row.storageKey);

    if (!object) {
      throw new ConflictException({
        detail: 'The file is not in the storage yet; upload it, then confirm',
        code: 'not_uploaded',
      });
    }

    // The signature already held the upload to this type and size. Checked
    // again because the check costs nothing and the signature is the
    // storage's promise, not ours.
    if (object.sizeBytes !== row.sizeBytes || object.contentType !== row.mime) {
      throw new ConflictException({
        detail: 'The stored file is not the one announced',
        code: 'upload_mismatch',
      });
    }

    // Conditional, so two confirms racing set `confirmed_at` once.
    await this.db.attachment.updateMany({
      where: { id, status: 'pending' },
      data: { status: 'confirmed', confirmedAt: new Date() },
    });

    const confirmed = await this.db.attachment.findFirst({ where: { id }, select: VISIBLE });
    return toResponse(confirmed ?? row);
  }

  /**
   * A link to read a confirmed file, for whoever can see its request. A
   * pending one is nothing to look at yet, so it is not found.
   */
  async link(id: string, user: AuthenticatedUser): Promise<AttachmentLink> {
    const row = await this.db.attachment.findFirst({
      where: { id, status: 'confirmed', request: visibleRequests(user) },
      select: { storageKey: true },
    });

    if (!row) {
      throw new NotFoundException({ detail: 'Attachment not found' });
    }

    const signedAt = new Date();
    const url = await this.storage.downloadUrl({
      key: row.storageKey,
      expiresInSeconds: VIEW_LINK_SECONDS,
      signedAt,
    });

    return { url, expiresAt: new Date(signedAt.getTime() + VIEW_LINK_SECONDS * 1000) };
  }
}

function toResponse(row: Row): Attachment {
  return {
    id: row.id,
    requestId: row.requestId,
    requestEventId: row.requestEventId,
    uploadedById: row.uploadedById,
    status: row.status as AttachmentStatus,
    mime: row.mime,
    sizeBytes: row.sizeBytes,
    createdAt: row.createdAt,
    confirmedAt: row.confirmedAt,
  };
}

function fieldError(field: string, message: string): UnprocessableEntityException {
  return new UnprocessableEntityException({
    detail: 'Request validation failed',
    errors: [{ field, message }],
  });
}
