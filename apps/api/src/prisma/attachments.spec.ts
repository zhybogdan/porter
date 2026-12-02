import { randomUUID } from 'node:crypto';
import { JwtService } from '@nestjs/jwt';
import { Test } from '@nestjs/testing';
import { afterAll, beforeAll, beforeEach, describe, expect, it } from 'vitest';
import { AppModule } from '../app.module.js';
import type { Prisma } from '../generated/prisma/client.js';
import { type SeededOrg, seedOrg } from '../test/actors.js';
import { truncateAll } from '../test/db.js';
import { PrismaService } from './prisma.service.js';
import { runWithTenantContext, setTenant } from './tenant-context.js';
import { TENANT_DB, type TenantDb } from './tenant-db.js';

/**
 * What the `attachments` table guarantees on its own, before any endpoint
 * exists to write it (step 33). The keys are the part that matters: an
 * attachment belongs to a request of its own company, and to an event of
 * that same request, and no bug in a service can write it otherwise.
 */
describe('attachments table', () => {
  let prisma: PrismaService;
  let db: TenantDb;
  let jwt: JwtService;

  /** A company with one request and its `created` event, through the unscoped handle. */
  async function seedRequest(org: SeededOrg) {
    const property = await prisma.property.create({
      data: { orgId: org.orgId, name: 'Riverside', address: 'Riverside Street', timezone: 'Europe/Kyiv' },
    });

    const request = await prisma.request.create({
      data: {
        orgId: org.orgId,
        propertyId: property.id,
        locationKind: 'common_area',
        category: 'electrical',
        title: 'Lift light out',
        createdById: org.userId.resident,
        clientRequestId: randomUUID(),
      },
    });

    // Apart, not nested: `org_id` is part of the event's key to its
    // request, and a nested create will not take it.
    const event = await prisma.requestEvent.create({
      data: {
        orgId: org.orgId,
        requestId: request.id,
        actorId: org.userId.resident,
        type: 'created',
        toStatus: 'open',
        occurredAt: new Date(),
      },
    });

    return { requestId: request.id, eventId: event.id };
  }

  function attachment(
    org: SeededOrg,
    requestId: string,
    overrides: Partial<Prisma.AttachmentUncheckedCreateInput> = {},
  ): Prisma.AttachmentUncheckedCreateInput {
    return {
      orgId: org.orgId,
      requestId,
      uploadedById: org.userId.resident,
      storageKey: `${org.orgId}/${requestId}/${randomUUID()}`,
      mime: 'image/jpeg',
      sizeBytes: 250_000,
      ...overrides,
    };
  }

  beforeAll(async () => {
    const moduleRef = await Test.createTestingModule({ imports: [AppModule] }).compile();
    prisma = moduleRef.get(PrismaService);
    db = moduleRef.get(TENANT_DB);
    jwt = moduleRef.get(JwtService);
  });

  beforeEach(async () => {
    await truncateAll(prisma);
  });

  afterAll(async () => {
    await prisma.$disconnect();
  });

  it('takes a pending attachment of a request, and one of an event of that request', async () => {
    const alpha = await seedOrg(prisma, jwt, 'alpha');
    const { requestId, eventId } = await seedRequest(alpha);

    const plain = await prisma.attachment.create({ data: attachment(alpha, requestId) });
    expect(plain).toMatchObject({ status: 'pending', confirmedAt: null, requestEventId: null });

    await prisma.attachment.create({ data: attachment(alpha, requestId, { requestEventId: eventId }) });
  });

  it('refuses an event of another request, even of the same company', async () => {
    const alpha = await seedOrg(prisma, jwt, 'alpha');
    const first = await seedRequest(alpha);
    const second = await seedRequest(alpha);

    await expect(
      prisma.attachment.create({
        data: attachment(alpha, first.requestId, { requestEventId: second.eventId }),
      }),
    ).rejects.toThrow(/attachments_request_event_id_request_id_fkey|Foreign key/);
  });

  it('refuses a request, or an uploader, of another company', async () => {
    const alpha = await seedOrg(prisma, jwt, 'alpha');
    const beta = await seedOrg(prisma, jwt, 'beta');
    const theirs = await seedRequest(beta);
    const ours = await seedRequest(alpha);

    // Our org_id on their request: the composite key to `requests` refuses.
    await expect(
      prisma.attachment.create({ data: attachment(alpha, theirs.requestId) }),
    ).rejects.toThrow(/attachments_request_id_org_id_fkey|Foreign key/);

    // Their person on our request: the composite key to `users` refuses.
    await expect(
      prisma.attachment.create({
        data: attachment(alpha, ours.requestId, { uploadedById: beta.userId.resident }),
      }),
    ).rejects.toThrow(/attachments_uploaded_by_org_id_fkey|Foreign key/);
  });

  it('keeps the status and its moment together, and refuses what is not a file', async () => {
    const alpha = await seedOrg(prisma, jwt, 'alpha');
    const { requestId } = await seedRequest(alpha);

    const refused: [Partial<Prisma.AttachmentUncheckedCreateInput>, RegExp][] = [
      [{ status: 'confirmed' }, /attachments_confirmed_at_matches_status/],
      [{ confirmedAt: new Date() }, /attachments_confirmed_at_matches_status/],
      [{ status: 'uploaded' }, /attachments_status_valid/],
      [{ sizeBytes: 0 }, /attachments_size_positive/],
      [{ mime: '  ' }, /attachments_mime_not_blank/],
      [{ storageKey: ' ' }, /attachments_storage_key_not_blank/],
    ];

    for (const [overrides, constraint] of refused) {
      await expect(
        prisma.attachment.create({ data: attachment(alpha, requestId, overrides) }),
      ).rejects.toThrow(constraint);
    }

    await prisma.attachment.create({
      data: attachment(alpha, requestId, { status: 'confirmed', confirmedAt: new Date() }),
    });
  });

  it('refuses a second row for the same object in the storage', async () => {
    const alpha = await seedOrg(prisma, jwt, 'alpha');
    const { requestId } = await seedRequest(alpha);
    const storageKey = `${alpha.orgId}/${requestId}/${randomUUID()}`;

    await prisma.attachment.create({ data: attachment(alpha, requestId, { storageKey }) });
    await expect(
      prisma.attachment.create({ data: attachment(alpha, requestId, { storageKey }) }),
    ).rejects.toThrow(/storage_key/);
  });

  it('goes with its request', async () => {
    const alpha = await seedOrg(prisma, jwt, 'alpha');
    const { requestId, eventId } = await seedRequest(alpha);
    await prisma.attachment.create({ data: attachment(alpha, requestId, { requestEventId: eventId }) });

    await prisma.request.delete({ where: { id: requestId } });

    expect(await prisma.attachment.count()).toBe(0);
  });

  it('is scoped to the tenant, like every table with org_id', async () => {
    const alpha = await seedOrg(prisma, jwt, 'alpha');
    const beta = await seedOrg(prisma, jwt, 'beta');
    await prisma.attachment.create({ data: attachment(alpha, (await seedRequest(alpha)).requestId) });
    await prisma.attachment.create({ data: attachment(beta, (await seedRequest(beta)).requestId) });

    const seen = await runWithTenantContext(async () => {
      setTenant(alpha.orgId);
      return db.attachment.findMany({ select: { orgId: true } });
    });

    expect(seen).toEqual([{ orgId: alpha.orgId }]);
  });
});
