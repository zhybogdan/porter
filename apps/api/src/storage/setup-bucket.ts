import { existsSync } from 'node:fs';
import { resolve } from 'node:path';
import { loadEnvFile } from 'node:process';
import { validateEnv } from '../config/env.js';
import { ensureBucket } from './bucket.js';
import { createS3Client, storageOptionsFrom } from './storage.options.js';

/**
 * `pnpm storage:setup`: the attachments bucket, made once, outside the api.
 *
 * Without Nest: the job is one call, and an application context would also
 * connect to Postgres, which this has nothing to do with.
 */
async function main(): Promise<void> {
  // The same file the api reads, anchored the way `AppModule` anchors it
  // (from `dist/storage/`). Variables already set win, as in the api.
  const envFile = resolve(import.meta.dirname, '..', '..', '..', '..', '.env');
  if (existsSync(envFile)) {
    loadEnvFile(envFile);
  }

  const options = storageOptionsFrom(validateEnv(process.env));
  const client = createS3Client(options);

  try {
    const outcome = await ensureBucket(client, options.bucket);
    console.log(`storage: bucket ${options.bucket} ${outcome}`);
  } finally {
    client.destroy();
  }
}

main().catch((error: unknown) => {
  console.error(error);
  process.exit(1);
});
