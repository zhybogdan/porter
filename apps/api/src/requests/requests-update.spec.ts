import { randomUUID } from 'node:crypto';
import type { INestApplication } from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import { Test } from '@nestjs/testing';
import request from 'supertest';
import { afterAll, beforeAll, beforeEach, describe, expect, it } from 'vitest';
import { AppModule } from '../app.module.js';
import { configureApp } from '../app.setup.js';
import { PrismaService } from '../prisma/prisma.service.js';
import { type SeededOrg, seedOrg as seedOrgWith } from '../test/actors.js';
import { truncateAll } from '../test/db.js';
import type { TechnicianList } from '../users/dto/technician.response.js';
import type { MaintenanceRequest } from './dto/maintenance-request.response.js';

/**
 * PATCH /requests/:id and GET /technicians: step 31. Apart from
 * `requests.spec.ts` because that file is already the length past which
 * nobody reads a file to the end.
 */
describe('assigning and editing requests', () => {
  let app: INestApplication;
  let prisma: PrismaService;
  let jwt: JwtService;
  let server: Parameters<typeof request>[0];

  function seedOrg(label: string): Promise<SeededOrg> {
    return seedOrgWith(prisma, jwt, label);
  }

  /** A second account of one role in a company, beside the seeded one. */
  async function addUser(org: SeededOrg, role: 'technician' | 'resident', fullName: string) {
    const user = await prisma.user.create({
      data: {
        orgId: org.orgId,
        email: `${randomUUID()}@extra.test`,
        passwordHash: 'not-a-real-hash',
        role,
        fullName,
      },
    });
    return user.id;
  }

  /**
   * A company and one request in a common area, filed by its manager, in
   * the status asked for. The status and assignee are written straight to
   * the row: how they got there is the events' tests, not these.
   */
  async function seedRequest(status = 'open', assignedToId: string | null = null) {
    const alpha = await seedOrg('alpha');
    const property = await prisma.property.create({
      data: { orgId: alpha.orgId, name: 'Riverside', address: 'Riverside Street', timezone: 'Europe/Kyiv' },
    });

    const created = await request(server)
      .post('/requests')
      .set('Authorization', `Bearer ${alpha.token.manager}`)
      .send({
        clientRequestId: randomUUID(),
        propertyId: property.id,
        locationKind: 'common_area',
        category: 'electrical',
        title: 'Lift light out',
      })
      .expect(201);
    const id = (created.body as MaintenanceRequest).id;

    if (status !== 'open' || assignedToId !== null) {
      await prisma.request.update({
        where: { id },
        data: {
          status,
          assignedToId,
          closedAt: status === 'done' || status === 'cancelled' ? new Date() : null,
        },
      });
    }

    return { alpha, id, propertyId: property.id };
  }

  /** The current ETag, as a client would hold it. */
  async function etagOf(token: string, id: string): Promise<string> {
    const response = await request(server)
      .get(`/requests/${id}`)
      .set('Authorization', `Bearer ${token}`)
      .expect(200);
    return response.headers.etag as string;
  }

  function patch(token: string, id: string, payload: object, ifMatch?: string) {
    const call = request(server)
      .patch(`/requests/${id}`)
      .set('Authorization', `Bearer ${token}`);
    return (ifMatch === undefined ? call : call.set('If-Match', ifMatch)).send(payload);
  }

  /**
   * Read the ETag and PATCH with it, as a manager's form does, expecting
   * `status`. The status is a parameter, not a chained `.expect`, because
   * reading the ETag first makes this a promise, and a promise has no
   * `.expect` to chain.
   */
  async function edit(org: SeededOrg, id: string, payload: object, status: number) {
    const etag = await etagOf(org.token.manager, id);
    return patch(org.token.manager, id, payload, etag).expect(status);
  }

  function assignedEvents(requestId: string) {
    return prisma.requestEvent.findMany({
      where: { requestId, type: 'assigned' },
      orderBy: { occurredAt: 'asc' },
    });
  }

  function codeOf(response: request.Response): string | undefined {
    return (response.body as { code?: string }).code;
  }

  function fieldsOf(response: request.Response): string[] {
    const { errors = [] } = response.body as { errors?: { field: string }[] };
    return errors.map((error) => error.field);
  }

  beforeAll(async () => {
    const moduleRef = await Test.createTestingModule({ imports: [AppModule] }).compile();

    app = configureApp(moduleRef.createNestApplication());
    await app.init();

    prisma = app.get(PrismaService);
    jwt = app.get(JwtService);
    server = app.getHttpServer() as Parameters<typeof request>[0];
  });

  beforeEach(async () => {
    await truncateAll(prisma);
  });

  afterAll(async () => {
    await app.close();
  });

  describe('the technicians list', () => {
    it('gives a manager the company’s technicians by name, and nobody else’s', async () => {
      const alpha = await seedOrg('alpha');
      const beta = await seedOrg('beta');
      const anna = await addUser(alpha, 'technician', 'Anna Bondar');
      await addUser(alpha, 'resident', 'Ruslan Resident');

      const response = await request(server)
        .get('/technicians')
        .set('Authorization', `Bearer ${alpha.token.manager}`)
        .expect(200);

      // By name; the seeded one is "Demo technician". Only id and name:
      // no email, no role, and no resident or the other company's people.
      expect((response.body as TechnicianList).items).toEqual([
        { id: anna, fullName: 'Anna Bondar' },
        { id: alpha.userId.technician, fullName: 'Demo technician' },
      ]);
      expect(JSON.stringify(response.body)).not.toContain(beta.userId.technician);
    });

    it('is the manager’s alone', async () => {
      const alpha = await seedOrg('alpha');

      for (const role of ['technician', 'resident'] as const) {
        await request(server)
          .get('/technicians')
          .set('Authorization', `Bearer ${alpha.token[role]}`)
          .expect(403);
      }
      await request(server).get('/technicians').expect(401);
    });
  });

  describe('assigning', () => {
    it('puts a technician on an open request: assigned, in one event that names them', async () => {
      const { alpha, id } = await seedRequest();
      const before = await etagOf(alpha.token.manager, id);

      const response = await patch(alpha.token.manager, id, { assignedToId: alpha.userId.technician }, before).expect(200);
      const after = response.body as MaintenanceRequest;

      expect(after.status).toBe('assigned');
      expect(after.assignedToId).toBe(alpha.userId.technician);
      expect(response.headers.etag).not.toBe(before);
      expect(after.events.at(-1)).toMatchObject({
        type: 'assigned',
        actorId: alpha.userId.manager,
        assigneeId: alpha.userId.technician,
        fromStatus: 'open',
        toStatus: 'assigned',
        note: null,
      });

      // And the technician now sees it, and may start it.
      await request(server)
        .post(`/requests/${id}/events`)
        .set('Authorization', `Bearer ${alpha.token.technician}`)
        .send({ clientEventId: randomUUID(), type: 'status_changed', toStatus: 'in_progress' })
        .expect(201);
    });

    it('swaps one technician for another without moving the status', async () => {
      const { alpha, id } = await seedRequest();
      await edit(alpha, id, { assignedToId: alpha.userId.technician }, 200);
      const boris = await addUser(alpha, 'technician', 'Boris Kovalenko');

      const response = await edit(alpha, id, { assignedToId: boris }, 200);

      expect((response.body as MaintenanceRequest).status).toBe('assigned');
      const events = await assignedEvents(id);
      expect(events).toHaveLength(2);
      expect(events[1]).toMatchObject({ assigneeId: boris, fromStatus: null, toStatus: null });
    });

    it('hands a request in progress back to assigned, and the old technician loses it', async () => {
      const { alpha, id } = await seedRequest('in_progress');
      const boris = await addUser(alpha, 'technician', 'Boris Kovalenko');
      await prisma.request.update({ where: { id }, data: { assignedToId: alpha.userId.technician } });

      const response = await edit(alpha, id, { assignedToId: boris }, 200);

      expect(response.body as MaintenanceRequest).toMatchObject({ status: 'assigned', assignedToId: boris });
      expect((await assignedEvents(id))[0]).toMatchObject({
        assigneeId: boris,
        fromStatus: 'in_progress',
        toStatus: 'assigned',
      });

      // The conflict of section 7 starts here: the first technician, still
      // holding the request on their phone, can no longer close it.
      await request(server)
        .post(`/requests/${id}/events`)
        .set('Authorization', `Bearer ${alpha.token.technician}`)
        .send({ clientEventId: randomUUID(), type: 'status_changed', toStatus: 'done' })
        .expect(404);
    });

    it('takes the technician off: open again, and the event says nobody', async () => {
      const { alpha, id } = await seedRequest();
      await edit(alpha, id, { assignedToId: alpha.userId.technician }, 200);

      const response = await edit(alpha, id, { assignedToId: null }, 200);

      expect(response.body as MaintenanceRequest).toMatchObject({ status: 'open', assignedToId: null });
      expect((await assignedEvents(id))[1]).toMatchObject({
        assigneeId: null,
        fromStatus: 'assigned',
        toStatus: 'open',
      });
    });

    it('writes no event when the technician named is the one already there', async () => {
      const { alpha, id } = await seedRequest();
      await edit(alpha, id, { assignedToId: alpha.userId.technician }, 200);

      await edit(alpha, id, { assignedToId: alpha.userId.technician, priority: 'high' }, 200);

      expect(await assignedEvents(id)).toHaveLength(1);
    });

    it('refuses to reassign a done or cancelled request, and writes nothing', async () => {
      for (const status of ['done', 'cancelled']) {
        await truncateAll(prisma);
        const { alpha, id } = await seedRequest(status, null);
        const boris = await addUser(alpha, 'technician', 'Boris Kovalenko');

        const response = await edit(alpha, id, { assignedToId: boris }, 409);

        expect(codeOf(response)).toBe('request_closed');
        const row = await prisma.request.findUniqueOrThrow({ where: { id } });
        expect(row).toMatchObject({ status, assignedToId: null });
        expect(await assignedEvents(id)).toHaveLength(0);
      }
    });

    it('assigns only a technician of the caller’s company', async () => {
      const { alpha, id } = await seedRequest();
      const beta = await seedOrg('beta');

      const notTechnicians = [
        alpha.userId.resident,
        alpha.userId.manager,
        beta.userId.technician,
        randomUUID(),
      ];

      for (const assignedToId of notTechnicians) {
        const response = await edit(alpha, id, { assignedToId }, 422);
        expect(fieldsOf(response)).toEqual(['assignedToId']);
      }

      expect(await assignedEvents(id)).toHaveLength(0);
      await edit(alpha, id, { assignedToId: 'not-a-uuid' }, 422);
    });
  });

  describe('priority and due date', () => {
    it('changes them as plain fields, with no event', async () => {
      const { alpha, id } = await seedRequest();

      const set = await edit(alpha, id, { priority: 'urgent', dueAt: '2026-12-05T18:00:00.000Z' }, 200);
      expect(set.body as MaintenanceRequest).toMatchObject({
        priority: 'urgent',
        dueAt: '2026-12-05T18:00:00.000Z',
        status: 'open',
      });

      const cleared = await edit(alpha, id, { dueAt: null }, 200);
      expect(cleared.body as MaintenanceRequest).toMatchObject({ priority: 'urgent', dueAt: null });

      expect(await prisma.requestEvent.count({ where: { requestId: id } })).toBe(1);
    });

    it('refuses values the columns cannot hold', async () => {
      const { alpha, id } = await seedRequest();

      for (const [payload, field] of [
        [{ priority: null }, 'priority'],
        [{ priority: 'whenever' }, 'priority'],
        [{ dueAt: 'tomorrow' }, 'dueAt'],
        [{ dueAt: '2026-02-30T10:00:00Z' }, 'dueAt'],
      ] as const) {
        const response = await edit(alpha, id, payload, 422);
        expect(fieldsOf(response)).toEqual([field]);
      }
    });

    it('does not let the status or the filed fields through a PATCH', async () => {
      const { alpha, id } = await seedRequest();

      for (const payload of [{ status: 'done' }, { title: 'Other' }, { propertyId: randomUUID() }]) {
        await edit(alpha, id, payload, 422);
      }
      await edit(alpha, id, {}, 422);
    });
  });

  describe('who and which version', () => {
    it('is the manager’s alone, and answers another company’s request with 404', async () => {
      const { alpha, id } = await seedRequest();
      const beta = await seedOrg('beta');
      const etag = await etagOf(alpha.token.manager, id);

      for (const role of ['technician', 'resident'] as const) {
        await patch(alpha.token[role], id, { priority: 'high' }, etag).expect(403);
      }
      await patch(beta.token.manager, id, { priority: 'high' }, etag).expect(404);
    });

    it('wants If-Match, and refuses a stale one without writing anything', async () => {
      const { alpha, id } = await seedRequest();
      const stale = await etagOf(alpha.token.manager, id);
      await patch(alpha.token.manager, id, { priority: 'low' }, stale).expect(200);

      await patch(alpha.token.manager, id, { priority: 'high' }).expect(428);
      await patch(alpha.token.manager, id, { assignedToId: alpha.userId.technician }, stale).expect(412);

      const row = await prisma.request.findUniqueOrThrow({ where: { id } });
      expect(row).toMatchObject({ priority: 'low', status: 'open', assignedToId: null });
      expect(await assignedEvents(id)).toHaveLength(0);
    });

    it('goes stale when the status moves by an event, not when somebody comments', async () => {
      const { alpha, id } = await seedRequest();
      await edit(alpha, id, { assignedToId: alpha.userId.technician }, 200);
      const etag = await etagOf(alpha.token.manager, id);

      const events = (token: string, payload: object) =>
        request(server)
          .post(`/requests/${id}/events`)
          .set('Authorization', `Bearer ${token}`)
          .send({ clientEventId: randomUUID(), ...payload });

      await events(alpha.token.technician, { type: 'comment', note: 'On my way' }).expect(201);
      await patch(alpha.token.manager, id, { priority: 'high' }, etag).expect(200);

      const fresh = await etagOf(alpha.token.manager, id);
      await events(alpha.token.technician, { type: 'status_changed', toStatus: 'in_progress' }).expect(201);
      await patch(alpha.token.manager, id, { assignedToId: null }, fresh).expect(412);
    });
  });

  describe('the database', () => {
    it('refuses an assignee on any event but an assignment, and a half-moved assignment', async () => {
      const { alpha, id } = await seedRequest();
      const base = {
        orgId: alpha.orgId,
        requestId: id,
        actorId: alpha.userId.manager,
        occurredAt: new Date(),
      };

      await expect(
        prisma.requestEvent.create({
          data: { ...base, type: 'comment', note: 'Hi', assigneeId: alpha.userId.technician },
        }),
      ).rejects.toThrow(/request_events_assignee_only_on_assigned/);

      await expect(
        prisma.requestEvent.create({
          data: { ...base, type: 'assigned', assigneeId: alpha.userId.technician, fromStatus: 'open' },
        }),
      ).rejects.toThrow(/request_events_assigned_shape/);
    });

    it('refuses an assignee from another company by the composite key', async () => {
      const { alpha, id } = await seedRequest();
      const beta = await seedOrg('beta');

      await expect(
        prisma.requestEvent.create({
          data: {
            orgId: alpha.orgId,
            requestId: id,
            actorId: alpha.userId.manager,
            type: 'assigned',
            assigneeId: beta.userId.technician,
            occurredAt: new Date(),
          },
        }),
      ).rejects.toThrow(/assignee_id_org_id_fkey|Foreign key/);
    });
  });
});
