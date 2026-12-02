import { HeadObjectCommand, type S3Client } from '@aws-sdk/client-s3';
import {
  Inject,
  Injectable,
  Logger,
  type OnModuleDestroy,
  ServiceUnavailableException,
} from '@nestjs/common';
import { createS3Client, STORAGE_OPTIONS, type StorageOptions } from './storage.options.js';

/** What the storage says about an object that is there. */
export interface StoredObject {
  sizeBytes: number;
  contentType: string | null;
}

/**
 * The api's door to the attachment storage. Everything that talks to the
 * bucket goes through here, so "the storage is down" has one translation:
 * 503, with the cause in the log and not in the answer.
 *
 * There is no "create bucket" here, on purpose. In production the key is
 * scoped to objects in one bucket and has no right to make one; the bucket
 * is set up once, outside the api (`bucket.ts`).
 */
@Injectable()
export class StorageService implements OnModuleDestroy {
  private readonly logger = new Logger(StorageService.name);
  private readonly client: S3Client;
  private readonly bucket: string;

  constructor(@Inject(STORAGE_OPTIONS) options: StorageOptions) {
    this.client = createS3Client(options);
    this.bucket = options.bucket;
  }

  /**
   * The object's size and type, or null when there is no such object. What
   * step 33's confirm asks before it believes an upload happened.
   */
  async stat(key: string): Promise<StoredObject | null> {
    try {
      const head = await this.client.send(
        new HeadObjectCommand({ Bucket: this.bucket, Key: key }),
      );

      return { sizeBytes: head.ContentLength ?? 0, contentType: head.ContentType ?? null };
    } catch (error) {
      if (httpStatusOf(error) === 404) {
        return null;
      }

      throw this.unavailable(error);
    }
  }

  onModuleDestroy(): void {
    this.client.destroy();
  }

  /**
   * Any failure but "not found" is the storage's, not the caller's: down,
   * unreachable, refusing our key. The client can do nothing about any of
   * them except try later, which is what 503 says. The cause goes to the log
   * only: an S3 error can name the bucket and the endpoint.
   */
  private unavailable(error: unknown): ServiceUnavailableException {
    this.logger.error(`storage call failed: ${describe(error)}`);
    return new ServiceUnavailableException({
      detail: 'File storage is unavailable; try again later',
    });
  }
}

/** The HTTP status the storage answered with, or undefined if it never answered. */
export function httpStatusOf(error: unknown): number | undefined {
  if (typeof error !== 'object' || error === null || !('$metadata' in error)) {
    return undefined;
  }

  const metadata = (error as { $metadata?: { httpStatusCode?: number } }).$metadata;
  return metadata?.httpStatusCode;
}

function describe(error: unknown): string {
  return error instanceof Error ? `${error.name}: ${error.message}` : String(error);
}
