import { CreateBucketCommand, HeadBucketCommand, type S3Client } from '@aws-sdk/client-s3';
import { httpStatusOf } from './storage.service.js';

/**
 * Make the bucket if it is not there. For `pnpm storage:setup` and the test
 * suite's global setup only, never the running api: its production key has
 * no right to create buckets.
 *
 * Waits for the storage first: `docker compose up -d` returns before MinIO
 * listens, and a setup that failed on the first refused connection would
 * fail on every fresh start.
 */
export async function ensureBucket(
  client: S3Client,
  bucket: string,
  { attempts = 30, delayMs = 1_000 } = {},
): Promise<'created' | 'existed'> {
  for (let attempt = 1; ; attempt += 1) {
    try {
      await client.send(new HeadBucketCommand({ Bucket: bucket }));
      return 'existed';
    } catch (error) {
      if (httpStatusOf(error) === 404) {
        await client.send(new CreateBucketCommand({ Bucket: bucket }));
        return 'created';
      }

      // Answered, but not with "no such bucket": a wrong key, a wrong
      // region. Waiting will not fix that.
      if (httpStatusOf(error) !== undefined || attempt >= attempts) {
        throw error;
      }

      await new Promise((resolve) => setTimeout(resolve, delayMs));
    }
  }
}
