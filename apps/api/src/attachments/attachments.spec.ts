import { randomUUID } from 'node:crypto';
import { DeleteObjectCommand, type S3Client } from '@aws-sdk/client-s3';
import type { INestApplication } from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import { Test } from '@nestjs/testing';
import request from 'supertest';
import { afterAll, afterEach, beforeAll, beforeEach, describe, expect, it } from 'vitest';
import { AppModule } from '../app.module.js';
import { configureApp } from '../app.setup.js';
import { validateEnv } from '../config/env.js';
import { PrismaService } from '../prisma/prisma.service.js';
import { createS3Client, storageOptionsFrom } from '../storage/storage.options.js';
import { StorageService } from '../storage/storage.service.js';
import { type SeededOrg, seedOrg as seedOrgWith } from '../test/actors.js';
import { truncateAll } from '../test/db.js';
import { MAX_ATTACHMENT_BYTES, UPLOAD_LINK_SECONDS, VIEW_LINK_SECONDS } from './attachment-rules.js';
import type {
  Attachment,
  AttachmentLink,
  PresignedUpload,
  UploadInstructions,
} from './dto/attachment.response.js';

/**
 * Presign, upload, confirm, view: step 33. Against the real MinIO, because
 * what is under test is mostly what the storage refuses, and a mock refuses
 * whatever the mock's author thought of.
 */
describe('attachments', () => {
  const storageOptions = storageOptionsFrom(validateEnv(process.env));
  let app: INestApplication;
  let prisma: PrismaService;
  let jwt: JwtService;
  let storage: StorageService;
  let s3: S3Client;
  let server: Parameters<typeof request>[0];

  /** Ten bytes that stand in for a photo: the storage does not look inside. */
  const PHOTO = new TextEncoder().encode('0123456789');

  function seedOrg(label: string): Promise<SeededOrg> {
    return seedOrgWith(prisma, jwt, label);
  }

  /**
   * A request filed by the company's resident, with its `created` event,
   * through the unscoped handle: how it got there is the requests' tests.
   * The event is written apart because a nested create does not take the
   * `org_id` of a composite key (step 32).
   */
  async function fileRequest(org: SeededOrg, propertyId: string, assignedToId: string | null) {
    const filed = await prisma.request.create({
      data: {
        orgId: org.orgId,
        propertyId,
        locationKind: 'common_area',
        category: 'plumbing',
        title: 'Leak under the sink',
        createdById: org.userId.resident,
        assignedToId,
        status: assignedToId === null ? 'open' : 'assigned',
        clientRequestId: randomUUID(),
      },
    });
    const event = await prisma.requestEvent.create({
      data: {
        orgId: org.orgId,
        requestId: filed.id,
        type: 'created',
        toStatus: 'open',
        actorId: org.userId.resident,
        occurredAt: new Date(),
      },
    });
    return { requestId: filed.id, eventId: event.id };
  }

  /** A company and a request of its resident, assigned to its technician. */
  async function seedRequest(label = 'alpha') {
    const org = await seedOrg(label);
    const property = await prisma.property.create({
      data: { orgId: org.orgId, name: 'Riverside', address: 'Riverside Street', timezone: 'Europe/Kyiv' },
    });
    const { requestId, eventId } = await fileRequest(org, property.id, org.userId.technician);

    return { org, requestId, eventId, propertyId: property.id };
  }

  async function addResident(org: SeededOrg) {
    const user = await prisma.user.create({
      data: {
        orgId: org.orgId,
        email: `${randomUUID()}@neighbour.test`,
        passwordHash: 'not-a-real-hash',
        role: 'resident',
        fullName: 'Nina Neighbour',
      },
    });
    return jwt.signAsync({ sub: user.id, org: org.orgId, role: 'resident' });
  }

  function presign(token: string, body: object) {
    return request(server)
      .post('/attachments/presign')
      .set('Authorization', `Bearer ${token}`)
      .send(body);
  }

  function confirm(token: string, id: string) {
    return request(server)
      .post(`/attachments/${id}/confirm`)
      .set('Authorization', `Bearer ${token}`);
  }

  function link(token: string, id: string) {
    return request(server)
      .get(`/attachments/${id}/url`)
      .set('Authorization', `Bearer ${token}`);
  }

  /**
   * PUT the bytes the way a phone would. `Content-Length` is left to fetch,
   * which counts the body itself: a client cannot claim one size and send
   * another, so the test cannot either.
   */
  function upload(instructions: UploadInstructions, body: Uint8Array, headers = instructions.headers) {
    const rest = Object.fromEntries(
      Object.entries(headers).filter(([name]) => name.toLowerCase() !== 'content-length'),
    );
    return fetch(instructions.url, { method: instructions.method, headers: rest, body });
  }

  /** Announced, uploaded and confirmed by the resident. */
  async function confirmedPhoto(org: SeededOrg, requestId: string): Promise<Attachment> {
    const presigned = (
      await presign(org.token.resident, { requestId, mime: 'image/jpeg', sizeBytes: PHOTO.length }).expect(201)
    ).body as PresignedUpload;
    expect((await upload(presigned.upload, PHOTO)).status).toBe(200);
    return (await confirm(org.token.resident, presigned.attachment.id).expect(200)).body as Attachment;
  }

  function fieldsOf(response: request.Response): string[] {
    const { errors = [] } = response.body as { errors?: { field: string }[] };
    return errors.map((error) => error.field);
  }

  function codeOf(response: request.Response): string | undefined {
    return (response.body as { code?: string }).code;
  }

  beforeAll(async () => {
    const moduleRef = await Test.createTestingModule({ imports: [AppModule] }).compile();

    app = configureApp(moduleRef.createNestApplication());
    await app.init();

    prisma = app.get(PrismaService);
    jwt = app.get(JwtService);
    storage = app.get(StorageService);
    s3 = createS3Client(storageOptions);
    server = app.getHttpServer() as Parameters<typeof request>[0];
  });

  beforeEach(async () => {
    await truncateAll(prisma);
  });

  afterEach(async () => {
    // The test bucket outlives the database rows; leave it as it was found.
    const rows = await prisma.attachment.findMany({ select: { storageKey: true } });
    for (const { storageKey } of rows) {
      await s3.send(new DeleteObjectCommand({ Bucket: storageOptions.bucket, Key: storageKey }));
    }
  });

  afterAll(async () => {
    s3.destroy();
    await app.close();
  });

  it('goes presign, upload, confirm, view, and the file comes back as sent', async () => {
    const { org, requestId } = await seedRequest();

    const presigned = await presign(org.token.resident, {
      requestId,
      mime: 'image/jpeg',
      sizeBytes: PHOTO.length,
    }).expect(201);
    const { attachment, upload: instructions } = presigned.body as PresignedUpload;

    expect(attachment).toMatchObject({ requestId, status: 'pending', confirmedAt: null });
    expect(instructions.method).toBe('PUT');
    expect(instructions.headers).toEqual({ 'Content-Type': 'image/jpeg', 'Content-Length': '10' });
    // The link carries a signature, not our secret.
    expect(instructions.url).toContain('X-Amz-Signature=');
    expect(instructions.url).not.toContain(storageOptions.secretAccessKey);
    expect(JSON.stringify(presigned.body)).not.toContain('storageKey');

    expect((await upload(instructions, PHOTO)).status).toBe(200);

    const confirmed = (await confirm(org.token.resident, attachment.id).expect(200)).body as Attachment;
    expect(confirmed.status).toBe('confirmed');
    expect(confirmed.confirmedAt).not.toBeNull();

    const view = (await link(org.token.resident, attachment.id).expect(200)).body as AttachmentLink;
    const fetched = await fetch(view.url);
    expect(fetched.status).toBe(200);
    expect(new Uint8Array(await fetched.arrayBuffer())).toEqual(PHOTO);
  });

  describe('what the storage refuses', () => {
    it('refuses a file bigger than the one announced, and stores nothing', async () => {
      const { org, requestId } = await seedRequest();
      const presigned = (
        await presign(org.token.resident, { requestId, mime: 'image/jpeg', sizeBytes: PHOTO.length }).expect(201)
      ).body as PresignedUpload;

      const bigger = new Uint8Array(PHOTO.length + 1);
      const refused = await upload(presigned.upload, bigger);

      expect(refused.status).toBe(403);
      const key = await prisma.attachment.findUniqueOrThrow({ where: { id: presigned.attachment.id } });
      expect(await storage.stat(key.storageKey)).toBeNull();
    });

    it('refuses a file sent as another type than announced', async () => {
      const { org, requestId } = await seedRequest();
      const presigned = (
        await presign(org.token.resident, { requestId, mime: 'image/jpeg', sizeBytes: PHOTO.length }).expect(201)
      ).body as PresignedUpload;

      const refused = await upload(presigned.upload, PHOTO, {
        ...presigned.upload.headers,
        'Content-Type': 'application/pdf',
      });

      expect(refused.status).toBe(403);
    });

    it('refuses an upload link past its five minutes', async () => {
      const key = `expiry-test/${randomUUID()}`;
      const url = await storage.uploadUrl({
        key,
        contentType: 'image/jpeg',
        sizeBytes: PHOTO.length,
        expiresInSeconds: UPLOAD_LINK_SECONDS,
        signedAt: new Date(Date.now() - (UPLOAD_LINK_SECONDS + 60) * 1000),
      });

      const refused = await fetch(url, {
        method: 'PUT',
        headers: { 'Content-Type': 'image/jpeg' },
        body: PHOTO,
      });

      expect(refused.status).toBe(403);
      expect(await storage.stat(key)).toBeNull();
    });

    it('refuses a view link past its fifteen minutes', async () => {
      const { org, requestId } = await seedRequest();
      const photo = await confirmedPhoto(org, requestId);
      const { storageKey } = await prisma.attachment.findUniqueOrThrow({ where: { id: photo.id } });

      const fresh = await storage.downloadUrl({ key: storageKey, expiresInSeconds: VIEW_LINK_SECONDS });
      const stale = await storage.downloadUrl({
        key: storageKey,
        expiresInSeconds: VIEW_LINK_SECONDS,
        signedAt: new Date(Date.now() - (VIEW_LINK_SECONDS + 60) * 1000),
      });

      expect((await fetch(fresh)).status).toBe(200);
      expect((await fetch(stale)).status).toBe(403);
    });
  });

  describe('what the api refuses at presign', () => {
    it('refuses a size over the limit, an empty file and a type not on the list', async () => {
      const { org, requestId } = await seedRequest();

      for (const body of [
        { requestId, mime: 'image/jpeg', sizeBytes: MAX_ATTACHMENT_BYTES + 1 },
        { requestId, mime: 'image/jpeg', sizeBytes: 0 },
        { requestId, mime: 'image/heic', sizeBytes: PHOTO.length },
      ]) {
        await presign(org.token.resident, body).expect(422);
      }
      expect(await prisma.attachment.count()).toBe(0);
    });

    it('takes exactly the limit', async () => {
      const { org, requestId } = await seedRequest();
      await presign(org.token.resident, { requestId, mime: 'image/png', sizeBytes: MAX_ATTACHMENT_BYTES }).expect(201);
    });

    it('refuses a request the caller cannot see: a neighbour’s, another company’s', async () => {
      const { org, requestId } = await seedRequest();
      const beta = await seedOrg('beta');
      const neighbour = await addResident(org);

      for (const token of [neighbour, beta.token.manager]) {
        const refused = await presign(token, { requestId, mime: 'image/jpeg', sizeBytes: 10 }).expect(422);
        expect(fieldsOf(refused)).toEqual(['requestId']);
      }
      expect(await prisma.attachment.count()).toBe(0);
    });

    it('refuses an event of another request', async () => {
      const { org, requestId, propertyId } = await seedRequest();
      const other = await fileRequest(org, propertyId, null);

      const refused = await presign(org.token.resident, {
        requestId,
        requestEventId: other.eventId,
        mime: 'image/jpeg',
        sizeBytes: 10,
      }).expect(422);
      expect(fieldsOf(refused)).toEqual(['requestEventId']);
    });

    it('ties a file to an event of its own request', async () => {
      const { org, requestId, eventId } = await seedRequest();
      const presigned = await presign(org.token.technician, {
        requestId,
        requestEventId: eventId,
        mime: 'image/webp',
        sizeBytes: 10,
      }).expect(201);
      expect((presigned.body as PresignedUpload).attachment.requestEventId).toBe(eventId);
    });
  });

  describe('confirm', () => {
    it('is a conflict until the file is in the storage', async () => {
      const { org, requestId } = await seedRequest();
      const presigned = (
        await presign(org.token.resident, { requestId, mime: 'image/jpeg', sizeBytes: 10 }).expect(201)
      ).body as PresignedUpload;

      const refused = await confirm(org.token.resident, presigned.attachment.id).expect(409);
      expect(codeOf(refused)).toBe('not_uploaded');
      expect((await prisma.attachment.findUniqueOrThrow({ where: { id: presigned.attachment.id } })).status).toBe(
        'pending',
      );
    });

    it('is the uploader’s alone: nobody else finds it, not even the manager', async () => {
      const { org, requestId } = await seedRequest();
      const beta = await seedOrg('beta');
      const presigned = (
        await presign(org.token.resident, { requestId, mime: 'image/jpeg', sizeBytes: PHOTO.length }).expect(201)
      ).body as PresignedUpload;
      await upload(presigned.upload, PHOTO);

      for (const token of [org.token.manager, org.token.technician, beta.token.manager]) {
        await confirm(token, presigned.attachment.id).expect(404);
      }
      await confirm(org.token.resident, presigned.attachment.id).expect(200);
    });

    it('is safe to repeat, and keeps the first moment', async () => {
      const { org, requestId } = await seedRequest();
      const first = await confirmedPhoto(org, requestId);

      const again = (await confirm(org.token.resident, first.id).expect(200)).body as Attachment;
      expect(again.confirmedAt).toEqual(first.confirmedAt);
    });

    it('notices a stored file that differs from the announced one', async () => {
      const { org, requestId } = await seedRequest();
      const presigned = (
        await presign(org.token.resident, { requestId, mime: 'image/jpeg', sizeBytes: PHOTO.length }).expect(201)
      ).body as PresignedUpload;
      await upload(presigned.upload, PHOTO);
      // The signature makes this impossible through the link; the row is
      // changed instead, which is the same disagreement seen from the other side.
      await prisma.attachment.update({ where: { id: presigned.attachment.id }, data: { sizeBytes: 11 } });

      const refused = await confirm(org.token.resident, presigned.attachment.id).expect(409);
      expect(codeOf(refused)).toBe('upload_mismatch');
    });
  });

  describe('view link', () => {
    it('is for whoever sees the request: the author, its technician, the manager', async () => {
      const { org, requestId } = await seedRequest();
      const photo = await confirmedPhoto(org, requestId);

      for (const role of ['resident', 'technician', 'manager'] as const) {
        await link(org.token[role], photo.id).expect(200);
      }
    });

    it('is nobody else’s: a neighbour, another company', async () => {
      const { org, requestId } = await seedRequest();
      const beta = await seedOrg('beta');
      const neighbour = await addResident(org);
      const photo = await confirmedPhoto(org, requestId);

      for (const token of [neighbour, beta.token.manager]) {
        await link(token, photo.id).expect(404);
      }
    });

    it('is not given for a file still pending', async () => {
      const { org, requestId } = await seedRequest();
      const presigned = (
        await presign(org.token.resident, { requestId, mime: 'image/jpeg', sizeBytes: 10 }).expect(201)
      ).body as PresignedUpload;

      await link(org.token.resident, presigned.attachment.id).expect(404);
    });
  });

  describe('on the request card', () => {
    function readRequest(token: string, id: string) {
      return request(server).get(`/requests/${id}`).set('Authorization', `Bearer ${token}`);
    }

    it('lists the confirmed photos, oldest first, with the event each came with', async () => {
      const { org, requestId, eventId } = await seedRequest();
      const first = await confirmedPhoto(org, requestId);

      const presigned = (
        await presign(org.token.resident, {
          requestId,
          requestEventId: eventId,
          mime: 'image/png',
          sizeBytes: PHOTO.length,
        }).expect(201)
      ).body as PresignedUpload;
      expect((await upload(presigned.upload, PHOTO)).status).toBe(200);
      const second = (await confirm(org.token.resident, presigned.attachment.id).expect(200)).body as Attachment;

      for (const role of ['resident', 'technician', 'manager'] as const) {
        const card = (await readRequest(org.token[role], requestId).expect(200)).body as {
          attachments: Attachment[];
        };
        expect(card.attachments).toEqual([first, second]);
      }
    });

    it('leaves out a photo still being uploaded', async () => {
      const { org, requestId } = await seedRequest();
      await presign(org.token.resident, { requestId, mime: 'image/jpeg', sizeBytes: 10 }).expect(201);

      const card = (await readRequest(org.token.manager, requestId).expect(200)).body as {
        attachments: Attachment[];
      };
      expect(card.attachments).toEqual([]);
    });

    it('does not show another request’s photos', async () => {
      const { org, requestId, propertyId } = await seedRequest();
      const other = await fileRequest(org, propertyId, null);
      await confirmedPhoto(org, other.requestId);

      const card = (await readRequest(org.token.manager, requestId).expect(200)).body as {
        attachments: Attachment[];
      };
      expect(card.attachments).toEqual([]);
    });
  });

  it('is for signed-in callers only', async () => {
    const id = randomUUID();
    await request(server).post('/attachments/presign').send({}).expect(401);
    await request(server).post(`/attachments/${id}/confirm`).expect(401);
    await request(server).get(`/attachments/${id}/url`).expect(401);
  });
});
