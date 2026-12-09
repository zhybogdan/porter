import { randomUUID } from 'node:crypto';
import { readFileSync } from 'node:fs';
import { join } from 'node:path';
import { DeleteObjectCommand, PutObjectCommand, type S3Client } from '@aws-sdk/client-s3';
import type { INestApplication } from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import { Test } from '@nestjs/testing';
import request from 'supertest';
import { afterAll, afterEach, beforeAll, beforeEach, describe, expect, it } from 'vitest';
import { AppModule } from '../app.module.js';
import { configureApp } from '../app.setup.js';
import { etagOf } from '../common/concurrency/etag.js';
import { validateEnv } from '../config/env.js';
import type { UserRole } from '../generated/prisma/enums.js';
import { PrismaService } from '../prisma/prisma.service.js';
import { createS3Client, storageOptionsFrom } from '../storage/storage.options.js';
import { seedOrg } from '../test/actors.js';
import { truncateAll } from '../test/db.js';

/**
 * The permission matrix of requests, attachments and technicians: step 34.
 *
 * The table is not written here. It is the one in the README, read and
 * walked cell by cell, so the table a reviewer reads and the table the suite
 * checks cannot drift apart: change a cell, and the API has to follow.
 */

const REPO = join(import.meta.dirname, '..', '..', '..', '..');

const ACTORS = [
  'Manager',
  'Assigned technician',
  'Other technician',
  'Author',
  'Neighbour',
  "Other company's manager",
  'No token',
] as const;
type Actor = (typeof ACTORS)[number];

interface Cell {
  action: string;
  actor: Actor;
  expected: string;
}

/** The rows of the table under `## Permissions`, as written. */
function readMatrix(): { actors: string[]; rows: { action: string; cells: string[] }[] } {
  const readme = readFileSync(join(REPO, 'README.md'), 'utf8');
  const section = readme.split(/^## Permissions$/m)[1]?.split(/^## /m)[0];
  if (section === undefined) {
    throw new Error('README.md has no "## Permissions" section');
  }

  const lines = section
    .split('\n')
    .map((line) => line.trim())
    .filter((line) => line.startsWith('|'));
  const split = (line: string) =>
    line
      .slice(1, -1)
      .split('|')
      .map((cell) => cell.trim());

  // The first line is the header, the second the `:---` separator.
  const [header, , ...body] = lines.map(split);
  if (header === undefined) {
    throw new Error('The "## Permissions" section has no table');
  }

  return {
    actors: header.slice(1),
    rows: body.map(([action = '', ...cells]) => ({ action, cells })),
  };
}

/** "`POST /requests/:id/events` comment" → "POST /requests/:id/events". */
function routeOf(action: string): string {
  const route = /^`([A-Z]+ \S+)`/.exec(action)?.[1];
  if (route === undefined) {
    throw new Error(`A row must start with a route in backticks: ${action}`);
  }
  return route;
}

/** Every route under the prefixes the matrix covers, from the contract. */
function contractRoutes(): string[] {
  const contract = JSON.parse(
    readFileSync(join(REPO, 'packages', 'contract', 'openapi.json'), 'utf8'),
  ) as { paths: Record<string, Record<string, unknown>> };

  return Object.entries(contract.paths)
    .filter(([path]) => /^\/(requests|attachments|technicians)\b/.test(path))
    .flatMap(([path, methods]) =>
      Object.keys(methods).map(
        (method) => `${method.toUpperCase()} ${path.replace(/\{\w+\}/g, ':id')}`,
      ),
    );
}

const matrix = readMatrix();
const cells: Cell[] = matrix.rows.flatMap(({ action, cells: row }) =>
  row.map((expected, column) => ({
    action,
    actor: matrix.actors[column] as Actor,
    expected,
  })),
);

describe('permission matrix', () => {
  const storageOptions = storageOptionsFrom(validateEnv(process.env));
  let app: INestApplication;
  let prisma: PrismaService;
  let jwt: JwtService;
  let s3: S3Client;
  let server: Parameters<typeof request>[0];

  /** Ten bytes that stand in for a photo: the storage does not look inside. */
  const PHOTO = new TextEncoder().encode('0123456789');

  /** What one test sees: a request, the people around it, a token each. */
  interface World {
    orgId: string;
    propertyId: string;
    requestId: string;
    authorId: string;
    token: Record<Actor, string | null>;
  }

  let world: World;

  async function addUser(orgId: string, role: UserRole, name: string) {
    const user = await prisma.user.create({
      data: {
        orgId,
        email: `${randomUUID()}@matrix.test`,
        passwordHash: 'not-a-real-hash',
        role,
        fullName: name,
      },
    });
    const token = await jwt.signAsync({ sub: user.id, org: orgId, role });
    return { id: user.id, token };
  }

  async function moveIn(orgId: string, propertyId: string, userId: string, label: string) {
    const unit = await prisma.unit.create({ data: { orgId, propertyId, label } });
    await prisma.residency.create({ data: { orgId, unitId: unit.id, userId } });
  }

  /**
   * Written with the unscoped handle: how the request got there is the
   * requests' own tests. The event is created apart because a nested create
   * does not take the `org_id` of a composite key (step 32).
   */
  async function seedWorld(): Promise<World> {
    const org = await seedOrg(prisma, jwt, 'alpha');
    const foreign = await seedOrg(prisma, jwt, 'beta');
    const otherTechnician = await addUser(org.orgId, 'technician', 'Oleg Other');
    const neighbour = await addUser(org.orgId, 'resident', 'Nina Neighbour');

    const property = await prisma.property.create({
      data: { orgId: org.orgId, name: 'Riverside', address: 'Riverside Street', timezone: 'Europe/Kyiv' },
    });
    await moveIn(org.orgId, property.id, org.userId.resident, '12');
    await moveIn(org.orgId, property.id, neighbour.id, '14');

    const filed = await prisma.request.create({
      data: {
        orgId: org.orgId,
        propertyId: property.id,
        locationKind: 'common_area',
        category: 'plumbing',
        title: 'Leak in the basement',
        createdById: org.userId.resident,
        assignedToId: org.userId.technician,
        status: 'assigned',
        clientRequestId: randomUUID(),
      },
    });
    await prisma.requestEvent.create({
      data: {
        orgId: org.orgId,
        requestId: filed.id,
        type: 'created',
        toStatus: 'open',
        actorId: org.userId.resident,
        occurredAt: new Date(),
      },
    });

    return {
      orgId: org.orgId,
      propertyId: property.id,
      requestId: filed.id,
      authorId: org.userId.resident,
      token: {
        Manager: org.token.manager,
        'Assigned technician': org.token.technician,
        'Other technician': otherTechnician.token,
        Author: org.token.resident,
        Neighbour: neighbour.token,
        "Other company's manager": foreign.token.manager,
        'No token': null,
      },
    };
  }

  /** A photo the author uploaded, in the storage and in the table. */
  async function authorsPhoto(status: 'pending' | 'confirmed'): Promise<string> {
    const storageKey = `${world.orgId}/${world.requestId}/${randomUUID()}`;
    await s3.send(
      new PutObjectCommand({
        Bucket: storageOptions.bucket,
        Key: storageKey,
        Body: PHOTO,
        ContentType: 'image/jpeg',
      }),
    );
    const row = await prisma.attachment.create({
      data: {
        orgId: world.orgId,
        requestId: world.requestId,
        uploadedById: world.authorId,
        status,
        storageKey,
        mime: 'image/jpeg',
        sizeBytes: PHOTO.length,
        confirmedAt: status === 'confirmed' ? new Date() : null,
      },
    });
    return row.id;
  }

  function call(method: 'get' | 'post' | 'patch', path: string, token: string | null) {
    const pending = request(server)[method](path);
    return token === null ? pending : pending.set('Authorization', `Bearer ${token}`);
  }

  /** The status, and for a list how many items came back: what a cell says. */
  function cellOf(response: request.Response, counted = false): string {
    if (!counted || response.status !== 200) {
      return String(response.status);
    }
    const { items } = response.body as { items?: unknown[] };
    const list = items ?? (response.body as unknown[]);
    return `${response.status} (${list.length})`;
  }

  /** What each row of the table does, by its first cell. */
  const ACTIONS: Record<string, (token: string | null) => Promise<string>> = {
    '`POST /requests` file a request': async (token) =>
      cellOf(
        await call('post', '/requests', token).send({
          clientRequestId: randomUUID(),
          propertyId: world.propertyId,
          locationKind: 'common_area',
          category: 'plumbing',
          title: 'Light out on the stairs',
        }),
      ),

    '`GET /requests` list': async (token) => cellOf(await call('get', '/requests', token), true),

    '`GET /requests/summary` counters': async (token) => {
      const response = await call('get', '/requests/summary', token);
      const { active } = response.body as { active?: number };
      return response.status === 200 ? `200 (${String(active)})` : String(response.status);
    },

    '`GET /requests/:id` read one': async (token) =>
      cellOf(await call('get', `/requests/${world.requestId}`, token)),

    '`POST /requests/:id/events` comment': async (token) =>
      cellOf(
        await call('post', `/requests/${world.requestId}/events`, token).send({
          clientEventId: randomUUID(),
          type: 'comment',
          note: 'Water is still coming in',
        }),
      ),

    '`POST /requests/:id/events` start the work': async (token) =>
      cellOf(
        await call('post', `/requests/${world.requestId}/events`, token).send({
          clientEventId: randomUUID(),
          type: 'status_changed',
          toStatus: 'in_progress',
        }),
      ),

    '`PATCH /requests/:id` set the priority': async (token) => {
      // The current version, so a refusal can only be about who is asking.
      const { updatedAt } = await prisma.request.findUniqueOrThrow({
        where: { id: world.requestId },
        select: { updatedAt: true },
      });
      return cellOf(
        await call('patch', `/requests/${world.requestId}`, token)
          .set('If-Match', etagOf(updatedAt))
          .send({ priority: 'high' }),
      );
    },

    '`GET /technicians` list': async (token) => cellOf(await call('get', '/technicians', token), true),

    '`POST /attachments/presign` announce a photo': async (token) =>
      cellOf(
        await call('post', '/attachments/presign', token).send({
          requestId: world.requestId,
          mime: 'image/jpeg',
          sizeBytes: PHOTO.length,
        }),
      ),

    "`POST /attachments/:id/confirm` confirm the author's upload": async (token) =>
      cellOf(await call('post', `/attachments/${await authorsPhoto('pending')}/confirm`, token)),

    '`GET /attachments/:id/url` view a confirmed photo': async (token) =>
      cellOf(await call('get', `/attachments/${await authorsPhoto('confirmed')}/url`, token)),
  };

  beforeAll(async () => {
    const moduleRef = await Test.createTestingModule({ imports: [AppModule] }).compile();

    app = configureApp(moduleRef.createNestApplication());
    await app.init();

    prisma = app.get(PrismaService);
    jwt = app.get(JwtService);
    s3 = createS3Client(storageOptions);
    server = app.getHttpServer() as Parameters<typeof request>[0];
  });

  beforeEach(async () => {
    await truncateAll(prisma);
    world = await seedWorld();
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

  describe('the table itself', () => {
    it('has the seven people as its columns, in order', () => {
      expect(matrix.actors).toEqual(ACTORS);
    });

    it('has a cell in every column of every row', () => {
      for (const { action, cells: row } of matrix.rows) {
        expect(row, action).toHaveLength(ACTORS.length);
        expect(row.every((cell) => cell !== ''), action).toBe(true);
      }
    });

    it('has a test for every row, and a row for every test', () => {
      expect(matrix.rows.map(({ action }) => action).sort()).toEqual(Object.keys(ACTIONS).sort());
    });

    it('has a row for every route of requests, attachments and technicians', () => {
      // A new endpoint lands in the contract; this fails until it has a row.
      const covered = new Set(matrix.rows.map(({ action }) => routeOf(action)));
      const missing = contractRoutes().filter((route) => !covered.has(route));

      expect(missing).toEqual([]);
    });
  });

  it.each(cells)('$action, as $actor: $expected', async ({ action, actor, expected }) => {
    const act = ACTIONS[action];
    if (act === undefined) {
      throw new Error(`No test for the row: ${action}`);
    }

    expect(await act(world.token[actor])).toBe(expected);
  });
});
