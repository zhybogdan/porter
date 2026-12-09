import { randomUUID } from 'node:crypto';
import type { INestApplication } from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import { Test } from '@nestjs/testing';
import request from 'supertest';
import { afterAll, beforeAll, beforeEach, describe, expect, it } from 'vitest';
import { AppModule } from '../app.module.js';
import { configureApp } from '../app.setup.js';
import { PrismaService } from '../prisma/prisma.service.js';
import { type SeededOrg, seedOrg } from '../test/actors.js';
import { truncateAll } from '../test/db.js';
import type { RequestCounts } from './dto/request-counts.dto.js';

/**
 * GET /requests/summary: step 36. Who may call it is the permission matrix;
 * this file is what each number counts and what it leaves out.
 */
describe('request counters', () => {
  let app: INestApplication;
  let prisma: PrismaService;
  let jwt: JwtService;
  let server: Parameters<typeof request>[0];

  let alpha: SeededOrg;
  let riverside: string;
  let lakeside: string;

  const HOUR = 60 * 60 * 1000;

  async function addProperty(org: SeededOrg, name: string) {
    const property = await prisma.property.create({
      data: { orgId: org.orgId, name, address: `${name} Street`, timezone: 'Europe/Kyiv' },
    });
    return property.id;
  }

  interface Shape {
    status?: 'open' | 'assigned' | 'in_progress' | 'done' | 'cancelled';
    assigned?: boolean;
    priority?: 'low' | 'normal' | 'high' | 'urgent';
    dueAt?: Date | null;
    propertyId?: string;
    org?: SeededOrg;
  }

  /**
   * One request written straight to the table: how it reached this shape is
   * the events' tests, not these. Assigned to the seeded technician when
   * `assigned`; a status past `open` without `assigned: false` implies one.
   */
  async function file({
    status = 'open',
    assigned = status !== 'open',
    priority = 'normal',
    dueAt = null,
    propertyId = riverside,
    org = alpha,
  }: Shape = {}) {
    await prisma.request.create({
      data: {
        orgId: org.orgId,
        propertyId,
        locationKind: 'common_area',
        category: 'plumbing',
        title: 'Leak',
        createdById: org.userId.resident,
        assignedToId: assigned ? org.userId.technician : null,
        status,
        priority,
        dueAt,
        closedAt: status === 'done' || status === 'cancelled' ? new Date() : null,
        clientRequestId: randomUUID(),
      },
    });
  }

  async function counts(query = '', token = alpha.token.manager): Promise<RequestCounts> {
    const response = await request(server)
      .get(`/requests/summary${query}`)
      .set('Authorization', `Bearer ${token}`)
      .expect(200);
    return response.body as RequestCounts;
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
    alpha = await seedOrg(prisma, jwt, 'alpha');
    riverside = await addProperty(alpha, 'Riverside');
    lakeside = await addProperty(alpha, 'Lakeside');
  });

  afterAll(async () => {
    await app.close();
  });

  it('counts zeros when there is nothing', async () => {
    expect(await counts()).toEqual({ active: 0, overdue: 0, unassigned: 0, urgent: 0 });
  });

  it('counts a request in every number it belongs to', async () => {
    // Overdue, unassigned and urgent at once: in all three, and once in active.
    await file({ priority: 'urgent', dueAt: new Date(Date.now() - HOUR) });

    expect(await counts()).toEqual({ active: 1, overdue: 1, unassigned: 1, urgent: 1 });
  });

  it('counts as overdue only a due date that has passed', async () => {
    await file({ status: 'assigned', dueAt: new Date(Date.now() - HOUR) });
    await file({ status: 'assigned', dueAt: new Date(Date.now() + HOUR) });
    await file({ status: 'assigned', dueAt: null });

    expect(await counts()).toMatchObject({ active: 3, overdue: 1 });
  });

  it('counts as unassigned only a request with nobody on it', async () => {
    await file({ status: 'open' });
    await file({ status: 'assigned' });
    await file({ status: 'in_progress' });

    expect(await counts()).toMatchObject({ active: 3, unassigned: 1 });
  });

  it('counts as urgent only the urgent priority, not high', async () => {
    await file({ priority: 'urgent' });
    await file({ priority: 'high' });

    expect(await counts()).toMatchObject({ active: 2, urgent: 1 });
  });

  it('leaves out done and cancelled requests from every number', async () => {
    // Each would count three times over if it were still in work.
    const burning = { assigned: false, priority: 'urgent', dueAt: new Date(Date.now() - HOUR) } as const;
    await file({ ...burning, status: 'done' });
    await file({ ...burning, status: 'cancelled' });

    expect(await counts()).toEqual({ active: 0, overdue: 0, unassigned: 0, urgent: 0 });
  });

  it('narrows to one building when asked', async () => {
    await file({ propertyId: riverside, priority: 'urgent' });
    await file({ propertyId: lakeside });
    await file({ propertyId: lakeside });

    expect(await counts(`?property=${riverside}`)).toEqual({
      active: 1,
      overdue: 0,
      unassigned: 1,
      urgent: 1,
    });
    expect(await counts(`?property=${lakeside}`)).toMatchObject({ active: 2, urgent: 0 });
  });

  it("never counts another company's requests, even by its building", async () => {
    const beta = await seedOrg(prisma, jwt, 'beta');
    const harbour = await addProperty(beta, 'Harbour');
    await file({ org: beta, propertyId: harbour, priority: 'urgent' });

    expect(await counts()).toMatchObject({ active: 0, urgent: 0 });
    expect(await counts(`?property=${harbour}`)).toMatchObject({ active: 0, urgent: 0 });
  });

  it('refuses a building that is not a uuid, and an unknown parameter', async () => {
    for (const query of ['?property=riverside', '?status=open']) {
      await request(server)
        .get(`/requests/summary${query}`)
        .set('Authorization', `Bearer ${alpha.token.manager}`)
        .expect(422);
    }
  });
});
