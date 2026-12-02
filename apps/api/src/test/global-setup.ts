import { execFileSync } from 'node:child_process';
import { createRequire } from 'node:module';
import { resolve } from 'node:path';
import { ensureBucket } from '../storage/bucket.js';
import { createS3Client, storageOptionsFrom } from '../storage/storage.options.js';
import { validateEnv } from '../config/env.js';

const REFUSAL = [
  '',
  'Refusing to run the suite.',
  '',
  'It truncates every table, so DATABASE_URL must point at the test database',
  'on port 5433. Start it with:',
  '',
  '  docker compose --profile test up -d --wait postgres-test',
  '',
].join('\n');

const STORAGE_REFUSAL = [
  '',
  'Refusing to run the suite.',
  '',
  'It writes and deletes objects, so STORAGE_BUCKET must be a test bucket,',
  'named with a -test suffix. The one in .env.test is porter-attachments-test.',
  '',
].join('\n');

const STORAGE_DOWN = [
  '',
  'The storage did not answer. Start MinIO with:',
  '',
  '  docker compose up -d --wait minio',
  '',
].join('\n');

/**
 * Before the suite: the migrations, and the test bucket.
 *
 * Migrations rather than a schema push: the suite then also proves that the
 * migration history replays from nothing, which is the one thing a push can
 * never tell us. The bucket is made by the same code `pnpm storage:setup`
 * runs, so the suite also proves that.
 *
 * Every refusal is printed and exits rather than throws: Vite's stack
 * formatter turns an Error raised in global setup into "code.charCodeAt is
 * not a function", and a refusal whose reason is unreadable is no better than
 * no refusal.
 */
export default async function setup(): Promise<void> {
  const url = process.env['DATABASE_URL'];

  if (!url?.includes(':5433/')) {
    console.error(`${REFUSAL}DATABASE_URL is currently: ${url ?? '(unset)'}\n`);
    process.exit(1);
  }

  const bucket = process.env['STORAGE_BUCKET'];

  // The same guard as the port above, for the same reason: one MinIO serves
  // development and tests, and the bucket name is all that keeps the suite
  // out of the development photos.
  if (!bucket?.endsWith('-test')) {
    console.error(`${STORAGE_REFUSAL}STORAGE_BUCKET is currently: ${bucket ?? '(unset)'}\n`);
    process.exit(1);
  }

  const prisma = createRequire(import.meta.url).resolve('prisma/build/index.js');

  execFileSync(process.execPath, [prisma, 'migrate', 'deploy'], {
    cwd: resolve(import.meta.dirname, '..', '..'),
    stdio: 'inherit',
  });

  const client = createS3Client(storageOptionsFrom(validateEnv(process.env)));

  try {
    // A few seconds, not the setup command's thirty: a suite started with
    // MinIO stopped should say so quickly.
    await ensureBucket(client, bucket, { attempts: 5 });
  } catch (error) {
    console.error(`${STORAGE_DOWN}${String(error)}\n`);
    process.exit(1);
  } finally {
    client.destroy();
  }
}
