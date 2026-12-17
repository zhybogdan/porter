import { randomUUID } from 'node:crypto';
import type { INestApplication } from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import { Test } from '@nestjs/testing';
import request from 'supertest';
import { afterAll, afterEach, beforeAll, beforeEach, describe, expect, it } from 'vitest';
import { AppModule } from '../app.module.js';
import { configureApp } from '../app.setup.js';
import { PrismaService } from '../prisma/prisma.service.js';
import { ROLES, type SeededOrg, seedOrg as seedOrgWith } from '../test/actors.js';
import { truncateAll } from '../test/db.js';
import type {
  MaintenanceRequest,
  MaintenanceRequestPage,
} from './dto/maintenance-request.response.js';

interface Building {
  propertyId: string;
  /** Unit ids by label. */
  unit: Record<string, string>;
}

describe('requests endpoints', () => {
  let app: INestApplication;
  let prisma: PrismaService;
  let jwt: JwtService;
  let server: Parameters<typeof request>[0];

  function seedOrg(label: string): Promise<SeededOrg> {
    return seedOrgWith(prisma, jwt, label);
  }

  /** A building with one unit per label, through the unscoped handle. */
  async function seedBuilding(orgId: string, name: string, ...labels: string[]): Promise<Building> {
    const property = await prisma.property.create({
      data: { orgId, name, address: `${name} Street`, timezone: 'Europe/Kyiv' },
    });

    const unit: Record<string, string> = {};

    for (const label of labels) {
      const row = await prisma.unit.create({
        data: { orgId, propertyId: property.id, label },
      });
      unit[label] = row.id;
    }

    return { propertyId: property.id, unit };
  }

  async function moveIn(orgId: string, unitId: string, userId: string): Promise<string> {
    const residency = await prisma.residency.create({ data: { orgId, unitId, userId } });
    return residency.id;
  }

  /** A body that is valid for a resident of `unitId` in `propertyId`. */
  function body(propertyId: string, unitId?: string, overrides: Record<string, unknown> = {}) {
    return {
      clientRequestId: randomUUID(),
      propertyId,
      ...(unitId === undefined
        ? { locationKind: 'common_area' }
        : { locationKind: 'unit', unitId }),
      category: 'plumbing',
      title: 'Kitchen tap drips',
      description: 'Since Monday, worse at night',
      ...overrides,
    };
  }

  function create(token: string, payload: object) {
    return request(server)
      .post('/requests')
      .set('Authorization', `Bearer ${token}`)
      .send(payload);
  }

  function read(token: string, id: string) {
    return request(server).get(`/requests/${id}`).set('Authorization', `Bearer ${token}`);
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

  // The rule every test here has to leave standing: no request exists without
  // its `created` event. Checked after each test rather than in one, so a
  // path that breaks it shows up wherever it happens to be taken.
  afterEach(async () => {
    const orphans = await prisma.request.count({ where: { events: { none: {} } } });
    expect(orphans).toBe(0);
  });

  afterAll(async () => {
    await app.close();
  });

  describe('creating', () => {
    it('lets every role create one, and answers with the request and its first event', async () => {
      const alpha = await seedOrg('alpha');
      const riverside = await seedBuilding(alpha.orgId, 'Riverside', '12B');
      await moveIn(alpha.orgId, riverside.unit['12B'] ?? '', alpha.userId.resident);

      for (const role of ROLES) {
        const payload = body(riverside.propertyId, riverside.unit['12B']);
        const response = await create(alpha.token[role], payload).expect(201);
        const created = response.body as MaintenanceRequest;

        expect(created).toMatchObject({
          propertyId: riverside.propertyId,
          unitId: riverside.unit['12B'],
          locationKind: 'unit',
          category: 'plumbing',
          title: 'Kitchen tap drips',
          description: 'Since Monday, worse at night',
          status: 'open',
          priority: 'normal',
          createdById: alpha.userId[role],
          assignedToId: null,
          dueAt: null,
          closedAt: null,
          clientRequestId: payload.clientRequestId,
        });
        expect(created.events).toEqual([
          expect.objectContaining({
            type: 'created',
            fromStatus: null,
            toStatus: 'open',
            actorId: alpha.userId[role],
            note: null,
          }),
        ]);
        expect(response.headers['etag']).toMatch(/^"/);
      }

      await request(server)
        .post('/requests')
        .send(body(riverside.propertyId))
        .expect(401);
    });

    it('keeps priority and due date out of the caller’s hands', async () => {
      // Decided with the owner 30.11.2026: set by the manager on step 30, so
      // a resident cannot file their own request as urgent.
      const alpha = await seedOrg('alpha');
      const riverside = await seedBuilding(alpha.orgId, 'Riverside');

      const response = await create(
        alpha.token.manager,
        body(riverside.propertyId, undefined, { priority: 'urgent' }),
      ).expect(422);

      expect(fieldsOf(response)).toEqual(['priority']);
    });

    it('refuses a body that does not say what and where', async () => {
      const alpha = await seedOrg('alpha');
      const riverside = await seedBuilding(alpha.orgId, 'Riverside', '12B');

      const response = await create(alpha.token.manager, {
        propertyId: riverside.propertyId,
        locationKind: 'basement',
        category: 'gardening',
        title: '   ',
      }).expect(422);

      expect(new Set(fieldsOf(response))).toEqual(
        new Set(['clientRequestId', 'locationKind', 'category', 'title']),
      );
    });

    it('wants a unit exactly when the problem is in a unit', async () => {
      const alpha = await seedOrg('alpha');
      const riverside = await seedBuilding(alpha.orgId, 'Riverside', '12B');

      const noUnit = await create(
        alpha.token.manager,
        body(riverside.propertyId, undefined, { locationKind: 'unit' }),
      ).expect(422);
      expect(fieldsOf(noUnit)).toEqual(['unitId']);

      const strayUnit = await create(
        alpha.token.manager,
        body(riverside.propertyId, riverside.unit['12B'], { locationKind: 'parking' }),
      ).expect(422);
      expect(fieldsOf(strayUnit)).toEqual(['unitId']);
    });
  });

  describe('where a request may be filed', () => {
    it('lets a resident file only in a building they live in now, and only for their own unit', async () => {
      const alpha = await seedOrg('alpha');
      const riverside = await seedBuilding(alpha.orgId, 'Riverside', '12B', '14A');
      const harbour = await seedBuilding(alpha.orgId, 'Harbour', '1A');
      const residency = await moveIn(alpha.orgId, riverside.unit['12B'] ?? '', alpha.userId.resident);

      // Own unit, and the building's common areas.
      await create(alpha.token.resident, body(riverside.propertyId, riverside.unit['12B'])).expect(201);
      await create(alpha.token.resident, body(riverside.propertyId)).expect(201);

      // The neighbour's door in the same building.
      const neighbour = await create(
        alpha.token.resident,
        body(riverside.propertyId, riverside.unit['14A']),
      ).expect(422);
      expect(fieldsOf(neighbour)).toEqual(['unitId']);

      // A building of the same company they do not live in.
      const elsewhere = await create(alpha.token.resident, body(harbour.propertyId)).expect(422);
      expect(fieldsOf(elsewhere)).toEqual(['propertyId']);

      // After moving out: the history stays, the right to file does not.
      await prisma.residency.update({
        where: { id: residency },
        data: { movedOutAt: new Date() },
      });
      await create(alpha.token.resident, body(riverside.propertyId, riverside.unit['12B'])).expect(422);
      await create(alpha.token.resident, body(riverside.propertyId)).expect(422);
    });

    it('lets a resident of two units file for either, naming which', async () => {
      // The debt of step 21: two flats, and the request says which one.
      const alpha = await seedOrg('alpha');
      const riverside = await seedBuilding(alpha.orgId, 'Riverside', '12B', '14A');
      await moveIn(alpha.orgId, riverside.unit['12B'] ?? '', alpha.userId.resident);
      await moveIn(alpha.orgId, riverside.unit['14A'] ?? '', alpha.userId.resident);

      for (const label of ['12B', '14A']) {
        const response = await create(
          alpha.token.resident,
          body(riverside.propertyId, riverside.unit[label]),
        ).expect(201);
        expect((response.body as MaintenanceRequest).unitId).toBe(riverside.unit[label]);
      }
    });

    it('lets staff file in any building of their company, for a unit of that building', async () => {
      const alpha = await seedOrg('alpha');
      const riverside = await seedBuilding(alpha.orgId, 'Riverside', '12B');
      const harbour = await seedBuilding(alpha.orgId, 'Harbour', '1A');

      for (const role of ['manager', 'technician'] as const) {
        await create(alpha.token[role], body(harbour.propertyId, harbour.unit['1A'])).expect(201);

        // A unit of another building of the same company.
        const mismatch = await create(
          alpha.token[role],
          body(harbour.propertyId, riverside.unit['12B']),
        ).expect(422);
        expect(fieldsOf(mismatch)).toEqual(['unitId']);
      }
    });

    it('answers a building of another company like one that does not exist', async () => {
      const alpha = await seedOrg('alpha');
      const beta = await seedOrg('beta');
      const betaTower = await seedBuilding(beta.orgId, 'Beta Tower', '1A');

      for (const propertyId of [betaTower.propertyId, randomUUID()]) {
        const response = await create(alpha.token.manager, body(propertyId)).expect(422);
        expect(fieldsOf(response)).toEqual(['propertyId']);
      }

      expect(await prisma.request.count()).toBe(0);
    });
  });

  describe('sending the same request twice', () => {
    it('returns the request already created instead of a second one', async () => {
      const alpha = await seedOrg('alpha');
      const riverside = await seedBuilding(alpha.orgId, 'Riverside');
      const payload = body(riverside.propertyId);

      const first = await create(alpha.token.manager, payload).expect(201);
      const second = await create(alpha.token.manager, payload).expect(200);

      expect(second.body).toEqual(first.body);
      expect(await prisma.request.count()).toBe(1);
      expect(await prisma.requestEvent.count()).toBe(1);
    });

    it('returns the first request even if the retry says something else', async () => {
      // Decided with the owner: the key, not the body, names the request. A
      // retry is the same tap of "send", whatever the client did since.
      const alpha = await seedOrg('alpha');
      const riverside = await seedBuilding(alpha.orgId, 'Riverside');
      const payload = body(riverside.propertyId);

      const first = await create(alpha.token.manager, payload).expect(201);
      const retry = await create(alpha.token.manager, { ...payload, title: 'Changed my mind' }).expect(200);

      expect((retry.body as MaintenanceRequest).id).toBe((first.body as MaintenanceRequest).id);
      expect((retry.body as MaintenanceRequest).title).toBe('Kitchen tap drips');
    });

    it('answers with the winner’s request when a send loses the race to the index', async () => {
      // The race the unique index exists for: a phone that sends, loses the
      // answer, and sends again while the first send is still writing. Both
      // look the key up, both find nothing, both insert, and the index lets
      // one through.
      //
      // Staged rather than hoped for. Firing parallel requests at this server
      // never produced the collision -- each one finished its lookup after
      // the previous one committed -- so a test built that way stayed green
      // with the catch removed. Here the first send is a transaction held
      // open by the test: the endpoint's lookup misses its uncommitted row,
      // the endpoint's insert waits on the index, and the test commits.
      const alpha = await seedOrg('alpha');
      const riverside = await seedBuilding(alpha.orgId, 'Riverside');
      const payload = body(riverside.propertyId);
      const author = alpha.userId.manager;

      let inserted!: () => void;
      const rowWritten = new Promise<void>((resolve) => (inserted = resolve));
      let release!: () => void;
      const released = new Promise<void>((resolve) => (release = resolve));

      const first = prisma.$transaction(
        async (tx) => {
          const row = await tx.request.create({
            data: {
              orgId: alpha.orgId,
              propertyId: riverside.propertyId,
              createdById: author,
              locationKind: 'common_area',
              category: 'plumbing',
              title: 'Kitchen tap drips',
              clientRequestId: payload.clientRequestId,
            },
          });
          await tx.requestEvent.create({
            data: {
              orgId: alpha.orgId,
              requestId: row.id,
              actorId: author,
              type: 'created',
              toStatus: 'open',
              occurredAt: new Date(),
            },
          });
          inserted();
          await released;
          return row.id;
        },
        { timeout: 15_000 },
      );

      await rowWritten;
      // `then` is what makes supertest send; without it nothing leaves.
      const second = create(alpha.token.manager, payload).then((response) => response);

      // Wait until the endpoint's insert is blocked on the held row, so the
      // collision is certain rather than likely.
      for (let tries = 0; ; tries += 1) {
        const [{ waiting = 0n } = {}] = await prisma.$queryRaw<{ waiting: bigint }[]>`
          SELECT count(*) AS waiting FROM pg_stat_activity
          WHERE wait_event_type = 'Lock' AND query ILIKE '%INSERT INTO%requests%'`;
        if (waiting > 0n) break;
        if (tries > 100) throw new Error('the endpoint never reached the index');
        await new Promise((resolve) => setTimeout(resolve, 50));
      }

      release();
      const winnerId = await first;
      const response = await second;

      expect(response.status).toBe(200);
      expect((response.body as MaintenanceRequest).id).toBe(winnerId);
      expect(await prisma.request.count()).toBe(1);
      expect(await prisma.requestEvent.count()).toBe(1);
    });

    it('does not let one author’s key collide with another’s', async () => {
      // Decided with the owner 30.11.2026: unique per author. With a global
      // key the technician would be answered with the manager's request.
      const alpha = await seedOrg('alpha');
      const riverside = await seedBuilding(alpha.orgId, 'Riverside');
      const payload = body(riverside.propertyId);

      const manager = await create(alpha.token.manager, payload).expect(201);
      const technician = await create(alpha.token.technician, payload).expect(201);

      expect((technician.body as MaintenanceRequest).id).not.toBe(
        (manager.body as MaintenanceRequest).id,
      );
    });
  });

  describe('all or nothing', () => {
    it('leaves no request behind when its first event cannot be written', async () => {
      // A request without its `created` event would be a request whose
      // history does not say it was ever opened, and the status replay of
      // week 5 would have nothing to start from. Forced here with a trigger
      // that refuses every event, because no honest input makes the second
      // insert fail after the first succeeded.
      const alpha = await seedOrg('alpha');
      const riverside = await seedBuilding(alpha.orgId, 'Riverside');

      await prisma.$executeRawUnsafe(`
        CREATE FUNCTION test_refuse_event() RETURNS trigger LANGUAGE plpgsql AS $$
        BEGIN RAISE EXCEPTION 'refused by test'; END; $$`);
      await prisma.$executeRawUnsafe(`
        CREATE TRIGGER test_refuse_event BEFORE INSERT ON request_events
        FOR EACH ROW EXECUTE FUNCTION test_refuse_event()`);

      try {
        await create(alpha.token.manager, body(riverside.propertyId)).expect(500);
        expect(await prisma.request.count()).toBe(0);
      } finally {
        await prisma.$executeRawUnsafe('DROP TRIGGER test_refuse_event ON request_events');
        await prisma.$executeRawUnsafe('DROP FUNCTION test_refuse_event()');
      }
    });
  });

  describe('reading one', () => {
    it('shows a request to its author, its assignee and the manager, and to nobody else', async () => {
      const alpha = await seedOrg('alpha');
      const beta = await seedOrg('beta');
      const riverside = await seedBuilding(alpha.orgId, 'Riverside', '12B', '14A');
      await moveIn(alpha.orgId, riverside.unit['12B'] ?? '', alpha.userId.resident);

      const neighbour = await prisma.user.create({
        data: {
          orgId: alpha.orgId,
          email: 'neighbour@alpha.test',
          passwordHash: 'not-a-real-hash',
          role: 'resident',
          fullName: 'Demo neighbour',
        },
      });
      await moveIn(alpha.orgId, riverside.unit['14A'] ?? '', neighbour.id);
      const neighbourToken = await jwt.signAsync({ sub: neighbour.id, org: alpha.orgId, role: 'resident' });

      const created = await create(
        alpha.token.resident,
        body(riverside.propertyId, riverside.unit['12B']),
      ).expect(201);
      const { id } = created.body as MaintenanceRequest;

      await read(alpha.token.resident, id).expect(200);
      await read(alpha.token.manager, id).expect(200);
      // Not assigned to them, not theirs: 404, like any id that is not there.
      await read(alpha.token.technician, id).expect(404);
      await read(neighbourToken, id).expect(404);
      await read(beta.token.manager, id).expect(404);
      await request(server).get(`/requests/${id}`).expect(401);

      await prisma.request.update({
        where: { id },
        data: { assignedToId: alpha.userId.technician, status: 'assigned' },
      });
      await read(alpha.token.technician, id).expect(200);
    });

    it('shows a technician the requests they filed themselves', async () => {
      const alpha = await seedOrg('alpha');
      const riverside = await seedBuilding(alpha.orgId, 'Riverside');

      const created = await create(alpha.token.technician, body(riverside.propertyId)).expect(201);
      await read(alpha.token.technician, (created.body as MaintenanceRequest).id).expect(200);
    });

    it('answers the same body it created, with the ETag', async () => {
      const alpha = await seedOrg('alpha');
      const riverside = await seedBuilding(alpha.orgId, 'Riverside');

      const created = await create(alpha.token.manager, body(riverside.propertyId)).expect(201);
      const fetched = await read(alpha.token.manager, (created.body as MaintenanceRequest).id).expect(200);

      expect(fetched.body).toEqual(created.body);
      expect(fetched.headers['etag']).toBe(created.headers['etag']);
    });

    it('answers a missing id with 404 and a malformed one with 400', async () => {
      const alpha = await seedOrg('alpha');

      await read(alpha.token.manager, randomUUID()).expect(404);
      await read(alpha.token.manager, 'not-a-uuid').expect(400);
    });
  });

  describe('listing', () => {
    function list(token: string, query: string = '') {
      return request(server).get(`/requests${query}`).set('Authorization', `Bearer ${token}`);
    }

    function titlesOf(response: request.Response): string[] {
      return (response.body as MaintenanceRequestPage).items.map((item) => item.title);
    }

    /** File a request through the API, so it has its `created` event. */
    async function file(token: string, propertyId: string, title: string, unitId?: string, description?: string) {
      const response = await create(token, body(propertyId, unitId, { title, description })).expect(201);
      return (response.body as MaintenanceRequest).id;
    }

    async function assign(id: string, technicianId: string): Promise<void> {
      await prisma.request.update({
        where: { id },
        data: { assignedToId: technicianId, status: 'assigned' },
      });
    }

    /** A second technician in the same company, who needs no token here. */
    async function otherTechnician(orgId: string): Promise<string> {
      const user = await prisma.user.create({
        data: {
          orgId,
          email: 'technician2@alpha.test',
          passwordHash: 'not-a-real-hash',
          role: 'technician',
          fullName: 'Second technician',
        },
      });
      return user.id;
    }

    /**
     * One company with something for every role to see or not see, and a
     * second company whose request nobody in the first may see.
     */
    async function seedScene() {
      const alpha = await seedOrg('alpha');
      const riverside = await seedBuilding(alpha.orgId, 'Riverside', '12B');
      const hillside = await seedBuilding(alpha.orgId, 'Hillside');
      await moveIn(alpha.orgId, riverside.unit['12B'] ?? '', alpha.userId.resident);
      const secondTech = await otherTechnician(alpha.orgId);

      await file(alpha.token.resident, riverside.propertyId, 'Resident tap', riverside.unit['12B']);
      await file(alpha.token.technician, riverside.propertyId, 'Stair light');
      const mine = await file(alpha.token.manager, hillside.propertyId, 'Lift noise');
      const theirs = await file(alpha.token.manager, riverside.propertyId, 'Gate stuck');
      await file(alpha.token.manager, hillside.propertyId, 'Roof leak');

      await assign(mine, alpha.userId.technician);
      await assign(theirs, secondTech);

      const beta = await seedOrg('beta');
      const elsewhere = await seedBuilding(beta.orgId, 'Elsewhere');
      await file(beta.token.manager, elsewhere.propertyId, 'Beta boiler');

      return { alpha, riverside, hillside, secondTech };
    }

    it('shows each role its own list of the same requests, newest first', async () => {
      const { alpha } = await seedScene();

      const expected = {
        manager: ['Roof leak', 'Gate stuck', 'Lift noise', 'Stair light', 'Resident tap'],
        technician: ['Lift noise', 'Stair light'],
        resident: ['Resident tap'],
      };

      for (const role of ROLES) {
        const response = await list(alpha.token[role]).expect(200);
        expect(titlesOf(response), role).toEqual(expected[role]);
        expect((response.body as MaintenanceRequestPage).nextCursor).toBeNull();
      }
    });

    it('answers an anonymous caller with 401', async () => {
      await request(server).get('/requests').expect(401);
    });

    it('leaves the history out of the list', async () => {
      const { alpha } = await seedScene();

      const response = await list(alpha.token.manager, '?limit=1').expect(200);
      const [first] = (response.body as MaintenanceRequestPage).items;

      expect(first).toBeDefined();
      expect(first).not.toHaveProperty('events');
      expect(first).toHaveProperty('status');
    });

    it('never widens what a caller sees with a filter', async () => {
      const { alpha, riverside, secondTech } = await seedScene();

      // Another technician's work: an empty page, not their requests.
      await list(alpha.token.technician, `?assignee=${secondTech}`)
        .expect(200)
        .then((response) => expect(titlesOf(response)).toEqual([]));

      // A resident asking for a technician's or a building's requests sees
      // only their own among them.
      await list(alpha.token.resident, `?assignee=${alpha.userId.technician}`)
        .expect(200)
        .then((response) => expect(titlesOf(response)).toEqual([]));
      await list(alpha.token.resident, `?property=${riverside.propertyId}`)
        .expect(200)
        .then((response) => expect(titlesOf(response)).toEqual(['Resident tap']));

      // A building where the technician has one visible request of three.
      await list(alpha.token.technician, `?property=${riverside.propertyId}`)
        .expect(200)
        .then((response) => expect(titlesOf(response)).toEqual(['Stair light']));
    });

    it('narrows by status, one or several, by assignee and by building', async () => {
      const { alpha, hillside, secondTech } = await seedScene();
      const token = alpha.token.manager;

      expect(titlesOf(await list(token, '?status=assigned').expect(200))).toEqual([
        'Gate stuck',
        'Lift noise',
      ]);
      expect(titlesOf(await list(token, '?status=open&status=assigned').expect(200))).toHaveLength(5);
      expect(titlesOf(await list(token, '?status=done').expect(200))).toEqual([]);
      expect(titlesOf(await list(token, `?assignee=${secondTech}`).expect(200))).toEqual([
        'Gate stuck',
      ]);
      expect(titlesOf(await list(token, `?property=${hillside.propertyId}`).expect(200))).toEqual([
        'Roof leak',
        'Lift noise',
      ]);
      expect(
        titlesOf(await list(token, `?property=${hillside.propertyId}&status=open`).expect(200)),
      ).toEqual(['Roof leak']);
    });

    it('refuses filters it cannot read with 422', async () => {
      const alpha = await seedOrg('alpha');
      const token = alpha.token.manager;

      for (const query of ['?status=closed', '?assignee=nobody', '?property=12', '?q=%20%20', '?limit=0']) {
        const response = await list(token, query).expect(422);
        expect(fieldsOf(response).length, query).toBeGreaterThan(0);
      }

      await list(token, '?cursor=not-a-cursor').expect(400);
    });

    it('finds words in the title or description, in any case', async () => {
      const alpha = await seedOrg('alpha');
      const riverside = await seedBuilding(alpha.orgId, 'Riverside');
      const token = alpha.token.manager;

      await file(token, riverside.propertyId, 'Kitchen TAP drips');
      await file(token, riverside.propertyId, 'Noise upstairs', undefined, 'Somebody left the tap running');
      await file(token, riverside.propertyId, 'Broken lamp');

      expect(titlesOf(await list(token, '?q=tap').expect(200))).toEqual([
        'Noise upstairs',
        'Kitchen TAP drips',
      ]);
    });

    it('takes % and _ and \\ as themselves, not as patterns', async () => {
      const alpha = await seedOrg('alpha');
      const riverside = await seedBuilding(alpha.orgId, 'Riverside');
      const token = alpha.token.manager;

      await file(token, riverside.propertyId, 'Boiler at 100% load');
      await file(token, riverside.propertyId, 'Boiler at 1000 litres');
      await file(token, riverside.propertyId, 'Panel A_1 tripped');
      await file(token, riverside.propertyId, 'Panel AX1 tripped');
      await file(token, riverside.propertyId, 'Path C:\\pump');

      const search = (q: string) => list(token, `?q=${encodeURIComponent(q)}`).expect(200);

      expect(titlesOf(await search('100%'))).toEqual(['Boiler at 100% load']);
      expect(titlesOf(await search('%'))).toEqual(['Boiler at 100% load']);
      expect(titlesOf(await search('A_1'))).toEqual(['Panel A_1 tripped']);
      expect(titlesOf(await search('_'))).toEqual(['Panel A_1 tripped']);
      expect(titlesOf(await search('C:\\p'))).toEqual(['Path C:\\pump']);
    });

    it('pages through a technician’s requests without losing who may see them', async () => {
      // The trap: visibility and the cursor are both an `OR`. Merged into one
      // object, the cursor's would replace the technician's, and page two
      // would show everybody's requests.
      const alpha = await seedOrg('alpha');
      const riverside = await seedBuilding(alpha.orgId, 'Riverside');
      const token = alpha.token.technician;

      const titles: string[] = [];
      for (let index = 1; index <= 7; index += 1) {
        const title = `Job ${index}`;
        const id = await file(alpha.token.manager, riverside.propertyId, title);
        if (index % 2 === 1) {
          await assign(id, alpha.userId.technician);
          titles.unshift(title);
        }
      }

      const seen: string[] = [];
      let cursor: string | null = null;
      let pages = 0;

      do {
        const query: string = `?limit=2${cursor ? `&cursor=${cursor}` : ''}`;
        const page = (await list(token, query).expect(200)).body as MaintenanceRequestPage;
        seen.push(...page.items.map((item) => item.title));
        cursor = page.nextCursor;
        pages += 1;
      } while (cursor !== null && pages < 10);

      expect(seen).toEqual(titles);
      expect(pages).toBe(2);
    });
  });

  describe('events', () => {
    function post(token: string, id: string, payload: object) {
      return request(server)
        .post(`/requests/${id}/events`)
        .set('Authorization', `Bearer ${token}`)
        .send(payload);
    }

    function move(toStatus: string, note?: string) {
      return { clientEventId: randomUUID(), type: 'status_changed', toStatus, note };
    }

    function comment(note: string) {
      return { clientEventId: randomUUID(), type: 'comment', note };
    }

    function codeOf(response: request.Response): string | undefined {
      return (response.body as { code?: string }).code;
    }

    /**
     * A company, a resident's request in their flat, and optionally the
     * company's technician assigned to it.
     */
    async function seedRequest(assigned: boolean) {
      const alpha = await seedOrg('alpha');
      const riverside = await seedBuilding(alpha.orgId, 'Riverside', '12B');
      await moveIn(alpha.orgId, riverside.unit['12B'] ?? '', alpha.userId.resident);

      const created = await create(alpha.token.resident, body(riverside.propertyId, riverside.unit['12B'])).expect(201);
      const id = (created.body as MaintenanceRequest).id;

      if (assigned) {
        await prisma.request.update({
          where: { id },
          data: { assignedToId: alpha.userId.technician, status: 'assigned' },
        });
      }

      return { alpha, riverside, id };
    }

    function statusEvents(requestId: string) {
      return prisma.requestEvent.count({ where: { requestId, type: 'status_changed' } });
    }

    it('lets the technician walk their request to done, one event per move', async () => {
      const { alpha, id } = await seedRequest(true);
      const token = alpha.token.technician;

      const started = await post(token, id, move('in_progress')).expect(201);
      expect((started.body as MaintenanceRequest).status).toBe('in_progress');
      expect((started.body as MaintenanceRequest).closedAt).toBeNull();

      const finished = await post(token, id, move('done', 'Washer replaced')).expect(201);
      const done = finished.body as MaintenanceRequest;

      expect(done.status).toBe('done');
      expect(done.closedAt).not.toBeNull();
      expect(done.events.slice(-2)).toEqual([
        expect.objectContaining({
          type: 'status_changed',
          fromStatus: 'assigned',
          toStatus: 'in_progress',
          actorId: alpha.userId.technician,
          note: null,
        }),
        expect.objectContaining({
          type: 'status_changed',
          fromStatus: 'in_progress',
          toStatus: 'done',
          note: 'Washer replaced',
        }),
      ]);
      expect(finished.headers['etag']).not.toBe(started.headers['etag']);
    });

    it('lets everyone who sees the request comment, in any status, without a new ETag', async () => {
      const { alpha, id } = await seedRequest(true);
      const before = await read(alpha.token.manager, id).expect(200);

      for (const role of ROLES) {
        const response = await post(alpha.token[role], id, comment(`From the ${role}`)).expect(201);
        expect(response.headers['etag']).toBe(before.headers['etag']);
      }

      await prisma.request.update({
        where: { id },
        data: { status: 'cancelled', closedAt: new Date() },
      });
      await post(alpha.token.resident, id, comment('Still dripping')).expect(201);

      const after = (await read(alpha.token.manager, id).expect(200)).body as MaintenanceRequest;
      expect(after.events.filter((event) => event.type === 'comment').map((event) => event.note)).toEqual([
        'From the manager',
        'From the technician',
        'From the resident',
        'Still dripping',
      ]);
    });

    it('keeps the card out of caches, so a comment is never hidden behind an unchanged ETag', async () => {
      const { alpha, id } = await seedRequest(true);
      const before = await read(alpha.token.manager, id).expect(200);
      expect(before.headers['cache-control']).toBe('no-store');

      await post(alpha.token.manager, id, comment('Seen it')).expect(201);
      const after = await read(alpha.token.manager, id).expect(200);

      // The reason the header is needed: the version did not move.
      expect(after.headers['etag']).toBe(before.headers['etag']);
      expect(after.headers['cache-control']).toBe('no-store');
      expect((after.body as MaintenanceRequest).events.at(-1)?.note).toBe('Seen it');
    });

    it('names who did each thing, by name and role, to everyone who sees the request', async () => {
      const { alpha, id } = await seedRequest(true);
      await prisma.user.update({ where: { id: alpha.userId.manager }, data: { fullName: 'Marta Manager' } });
      await post(alpha.token.manager, id, comment('On it')).expect(201);
      await post(alpha.token.technician, id, move('in_progress')).expect(201);

      for (const role of ROLES) {
        const card = (await read(alpha.token[role], id).expect(200)).body as MaintenanceRequest;
        expect(card.events.map((event) => [event.type, event.actor])).toEqual([
          ['created', { fullName: 'Demo resident', role: 'resident' }],
          ['comment', { fullName: 'Marta Manager', role: 'manager' }],
          ['status_changed', { fullName: 'Demo technician', role: 'technician' }],
        ]);
      }
    });

    it('refuses a body whose fields do not go together, naming the field', async () => {
      const { alpha, id } = await seedRequest(true);
      const token = alpha.token.manager;

      const cases: [object, string][] = [
        [{ clientEventId: randomUUID(), type: 'comment' }, 'note'],
        [comment('   '), 'note'],
        [{ ...comment('Hello'), toStatus: 'done' }, 'toStatus'],
        [{ clientEventId: randomUUID(), type: 'status_changed' }, 'toStatus'],
        [{ ...move('done'), type: 'assigned' }, 'type'],
        [move('closed'), 'toStatus'],
        [{ ...move('done'), clientEventId: 'nope' }, 'clientEventId'],
      ];

      for (const [payload, field] of cases) {
        const response = await post(token, id, payload).expect(422);
        expect(fieldsOf(response), JSON.stringify(payload)).toContain(field);
      }

      expect(await prisma.requestEvent.count({ where: { requestId: id } })).toBe(1);
    });

    it('answers a refused move with 409 and the rule that refused it', async () => {
      const { alpha, riverside, id } = await seedRequest(true);

      // The resident's own request, but a technician has it now.
      let response = await post(alpha.token.resident, id, move('cancelled')).expect(409);
      expect(codeOf(response)).toBe('not_allowed_for_role');

      // A technician who filed a request but is not its assignee.
      const own = await create(alpha.token.technician, body(riverside.propertyId)).expect(201);
      const ownId = (own.body as MaintenanceRequest).id;
      await prisma.request.update({
        where: { id: ownId },
        data: { assignedToId: alpha.userId.manager, status: 'assigned' },
      });
      response = await post(alpha.token.technician, ownId, move('in_progress')).expect(409);
      expect(codeOf(response)).toBe('not_assignee');

      response = await post(alpha.token.manager, id, move('assigned')).expect(409);
      expect(codeOf(response)).toBe('same_status');

      // Back from done: the manager only, and only with a reason.
      await post(alpha.token.manager, id, move('done')).expect(201);
      response = await post(alpha.token.manager, id, move('in_progress')).expect(409);
      expect(codeOf(response)).toBe('reason_required');
      const reopened = await post(alpha.token.manager, id, move('in_progress', 'Still dripping')).expect(201);
      expect((reopened.body as MaintenanceRequest).closedAt).toBeNull();

      await post(alpha.token.manager, id, move('cancelled')).expect(201);
      response = await post(alpha.token.manager, id, move('open')).expect(409);
      expect(codeOf(response)).toBe('cancelled_is_final');

      expect(await statusEvents(id)).toBe(3);
    });

    it('lets a resident cancel their own request while it is open', async () => {
      const { alpha, id } = await seedRequest(false);

      const response = await post(alpha.token.resident, id, move('cancelled')).expect(201);
      expect((response.body as MaintenanceRequest).status).toBe('cancelled');
    });

    it('answers 404 for a request the caller cannot see, and writes nothing', async () => {
      const { alpha, id } = await seedRequest(false);
      const beta = await seedOrg('beta');

      // Not assigned, did not file it: the technician cannot see it.
      await post(alpha.token.technician, id, comment('Hello')).expect(404);
      await post(beta.token.manager, id, comment('Hello')).expect(404);
      await post(alpha.token.manager, randomUUID(), comment('Hello')).expect(404);
      await post(alpha.token.manager, 'not-a-uuid', comment('Hello')).expect(400);
      await request(server).post(`/requests/${id}/events`).send(comment('Hello')).expect(401);

      expect(await prisma.requestEvent.count({ where: { requestId: id } })).toBe(1);
    });

    it('answers a repeated batch with the same request and no second event', async () => {
      // The phone that sent its queue, lost the answers, and sends it again.
      const { alpha, id } = await seedRequest(true);
      const token = alpha.token.technician;
      const batch = [comment('On my way'), move('in_progress'), move('done', 'Fixed')];

      for (const event of batch) {
        await post(token, id, event).expect(201);
      }
      const events = await prisma.requestEvent.count({ where: { requestId: id } });

      for (const event of batch) {
        const response = await post(token, id, event).expect(200);
        expect((response.body as MaintenanceRequest).status).toBe('done');
      }

      expect(await prisma.requestEvent.count({ where: { requestId: id } })).toBe(events);
    });

    it('refuses a key already used on another request', async () => {
      const { alpha, riverside, id } = await seedRequest(true);
      const other = await create(alpha.token.manager, body(riverside.propertyId)).expect(201);
      const event = comment('Hello');

      await post(alpha.token.manager, id, event).expect(201);
      const response = await post(alpha.token.manager, (other.body as MaintenanceRequest).id, event).expect(422);
      expect(fieldsOf(response)).toEqual(['clientEventId']);
    });

    it('answers with the earlier event when a retry loses the race to the index', async () => {
      // The same key twice at once: the test's send is held open, so the
      // endpoint misses it in its lookup and waits on the unique index.
      const { alpha, id } = await seedRequest(true);
      const event = comment('On my way');

      let inserted!: () => void;
      const rowWritten = new Promise<void>((resolve) => (inserted = resolve));
      let release!: () => void;
      const released = new Promise<void>((resolve) => (release = resolve));

      const first = prisma.$transaction(
        async (tx) => {
          await tx.requestEvent.create({
            data: {
              orgId: alpha.orgId,
              requestId: id,
              actorId: alpha.userId.technician,
              type: 'comment',
              note: event.note,
              clientEventId: event.clientEventId,
              occurredAt: new Date(),
            },
          });
          inserted();
          await released;
        },
        { timeout: 15_000 },
      );

      await rowWritten;
      const second = post(alpha.token.technician, id, event).then((response) => response);

      for (let tries = 0; ; tries += 1) {
        const [{ waiting = 0n } = {}] = await prisma.$queryRaw<{ waiting: bigint }[]>`
          SELECT count(*) AS waiting FROM pg_stat_activity
          WHERE wait_event_type = 'Lock' AND query ILIKE '%INSERT INTO%request_events%'`;
        if (waiting > 0n) break;
        if (tries > 100) throw new Error('the endpoint never reached the index');
        await new Promise((resolve) => setTimeout(resolve, 50));
      }

      release();
      await first;
      const response = await second;

      expect(response.status).toBe(200);
      expect(await prisma.requestEvent.count({ where: { requestId: id, type: 'comment' } })).toBe(1);
    });

    it('lets one of two simultaneous moves through and refuses the other', async () => {
      const { alpha, id } = await seedRequest(true);

      const responses = await Promise.all([
        post(alpha.token.technician, id, move('in_progress')).then((response) => response),
        post(alpha.token.manager, id, move('in_progress')).then((response) => response),
      ]);

      expect(responses.map((response) => response.status).sort()).toEqual([201, 409]);
      expect(await statusEvents(id)).toBe(1);
    });

    it('refuses a move whose status changed between its check and its write', async () => {
      // Staged, as the key race in `creating` is: parallel requests mostly
      // run one after the other, and then the second one is refused by the
      // rule check (`same_status`) before it ever reaches the write. Here
      // the test holds a status change open, so the endpoint reads the old
      // status, passes the check, and has to wait on the row.
      const { alpha, id } = await seedRequest(true);

      let changed!: () => void;
      const rowChanged = new Promise<void>((resolve) => (changed = resolve));
      let release!: () => void;
      const released = new Promise<void>((resolve) => (release = resolve));

      const first = prisma.$transaction(
        async (tx) => {
          await tx.request.update({ where: { id }, data: { status: 'in_progress' } });
          await tx.requestEvent.create({
            data: {
              orgId: alpha.orgId,
              requestId: id,
              actorId: alpha.userId.technician,
              type: 'status_changed',
              fromStatus: 'assigned',
              toStatus: 'in_progress',
              occurredAt: new Date(),
            },
          });
          changed();
          await released;
        },
        { timeout: 15_000 },
      );

      await rowChanged;
      // `assigned → cancelled` is a manager's move, checked against the
      // `assigned` the endpoint can still read.
      const second = post(alpha.token.manager, id, move('cancelled')).then((response) => response);

      for (let tries = 0; ; tries += 1) {
        const [{ waiting = 0n } = {}] = await prisma.$queryRaw<{ waiting: bigint }[]>`
          SELECT count(*) AS waiting FROM pg_stat_activity
          WHERE wait_event_type = 'Lock' AND query ILIKE '%UPDATE%requests%'`;
        if (waiting > 0n) break;
        if (tries > 100) throw new Error('the endpoint never reached the row');
        await new Promise((resolve) => setTimeout(resolve, 50));
      }

      release();
      await first;
      const response = await second;

      expect(response.status).toBe(409);
      expect(codeOf(response)).toBe('status_changed');

      const after = await prisma.request.findUniqueOrThrow({ where: { id } });
      expect(after.status).toBe('in_progress');
      expect(after.closedAt).toBeNull();
      expect(await statusEvents(id)).toBe(1);
    });
  });
});
