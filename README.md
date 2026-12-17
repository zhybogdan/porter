# Porter

Maintenance requests and amenity booking for managed apartment buildings.
One API, three surfaces: a Flutter app for residents and technicians, a web
console for managers.

> Work in progress. This README is a stub; the real one is a deliverable of
> the last milestone and must carry the demo URL, the three demo accounts, an
> architecture diagram, a "decisions and why" section and an explicit list of
> what is deliberately out of scope.

## Layout

```
apps/api        NestJS + Postgres
apps/web        Next.js
apps/mobile     Flutter (offline-first, own pubspec)
packages/
  contract      openapi.json + generated TypeScript client
  config        shared eslint / tsconfig
```

## Local development

Node is pinned in `.nvmrc`, pnpm in the `packageManager` field. Corepack
installs the exact pnpm version from that field, so nothing is installed
globally:

```bash
corepack enable pnpm
pnpm install
```

Postgres and MinIO (S3-compatible storage for attachments) run in docker.
Copy the env file first: compose has no fallback
credentials and will refuse to start without it.

```bash
cp .env.example .env
```

```bash
docker compose up -d
```

The MinIO console is at http://localhost:9001, signed in with
`STORAGE_ACCESS_KEY_ID` and `STORAGE_SECRET_ACCESS_KEY`. The api and web
join the same compose file as they are built.

## Demo accounts

Migrations, the attachments bucket and the demo data go in with one command,
and it can be run again as often as you like: migrations apply only what is
pending, an existing bucket is left alone and the seed upserts, so a second
run changes nothing.

```bash
pnpm db:setup
```

To rewrite just the demo rows, for instance after changing `SEED_PASSWORD`:

```bash
pnpm db:seed
```

Three accounts, one per role, all sharing the password in `SEED_PASSWORD`:

| Role | Email |
| :--- | :--- |
| Manager | `manager@porter.test` |
| Technician | `technician@porter.test` |
| Resident | `resident@porter.test` |

The seed also creates a second building with its own manager and resident.
They are not here to be logged into: they exist so that "a manager of one
building cannot see the other" is something the test suite can fail on rather
than something this README claims.

## Permissions

Who may do what to a maintenance request and its photos. Each cell is the
exact status code the API answers, because which refusal a caller gets is a
decision too: 403 means "you are signed in, but your role may not do this",
404 means "there is no such request for you", which also hides whether it
exists. In brackets, how many items a list returns; for the counters, how
many requests are still in work.

The request is filed by the author, assigned to the assigned technician, and
both residents live in its building. The other technician works for the same
company but is not assigned; the other company's manager has a full account of
their own.

<!-- The table below is read by apps/api/src/requests/permission-matrix.spec.ts:
     every cell is a test. Change a cell and the API must change with it. -->

| Action | Manager | Assigned technician | Other technician | Author | Neighbour | Other company's manager | No token |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `POST /requests` file a request | 201 | 201 | 201 | 201 | 201 | 422 | 401 |
| `GET /requests` list | 200 (1) | 200 (1) | 200 (0) | 200 (1) | 200 (0) | 200 (0) | 401 |
| `GET /requests/summary` counters | 200 (1) | 403 | 403 | 403 | 403 | 200 (0) | 401 |
| `GET /requests/:id` read one | 200 | 200 | 404 | 200 | 404 | 404 | 401 |
| `POST /requests/:id/events` comment | 201 | 201 | 404 | 201 | 404 | 404 | 401 |
| `POST /requests/:id/events` start the work | 201 | 201 | 404 | 409 | 404 | 404 | 401 |
| `PATCH /requests/:id` set the priority | 200 | 403 | 403 | 403 | 403 | 404 | 401 |
| `GET /technicians` list | 200 (2) | 403 | 403 | 403 | 403 | 200 (1) | 401 |
| `POST /attachments/presign` announce a photo | 201 | 201 | 422 | 201 | 422 | 422 | 401 |
| `POST /attachments/:id/confirm` confirm the author's upload | 404 | 404 | 404 | 200 | 404 | 404 | 401 |
| `GET /attachments/:id/url` view a confirmed photo | 200 | 200 | 404 | 200 | 404 | 404 | 401 |

Which status moves each role may make is a table of its own, tested pair by
pair in `apps/api/src/requests/request-transitions.spec.ts`. The row "start
the work" only proves that the endpoint asks it. A request in another
company's building is refused with 422 rather than 404 where the body names it,
because there the answer is about a field, not about the URL.

A photo is viewed through a signed link to the storage that works for fifteen
minutes, and a signed link cannot be taken back. Signing out removes the
photos from the screen, and after that the API gives no new links. A link
copied before signing out still opens until it expires. This is accepted:
it lasts fifteen minutes at most and reaches one photo the person was already
allowed to see.

## Tests

The integration suite runs over HTTP against a real Postgres, so it needs its
own database. It keeps its data in memory, listens on another port and is
truncated between tests, and the suite refuses to start if `DATABASE_URL`
points anywhere else. It also writes to MinIO, into its own bucket
`porter-attachments-test`, and refuses any bucket not named `-test`; it
creates that bucket itself.

```bash
pnpm db:test:up
```

```bash
docker compose up -d --wait minio
```

```bash
pnpm test
```
