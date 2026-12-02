import { S3Client } from '@aws-sdk/client-s3';
import type { Env } from '../config/env.js';

/** Where the attachments live and how to get in. */
export interface StorageOptions {
  endpoint: string;
  region: string;
  bucket: string;
  accessKeyId: string;
  secretAccessKey: string;
}

/** The Nest token for the options, so a test can point the app elsewhere. */
export const STORAGE_OPTIONS = Symbol('STORAGE_OPTIONS');

type StorageEnv = Pick<
  Env,
  | 'STORAGE_ENDPOINT'
  | 'STORAGE_REGION'
  | 'STORAGE_BUCKET'
  | 'STORAGE_ACCESS_KEY_ID'
  | 'STORAGE_SECRET_ACCESS_KEY'
>;

export function storageOptionsFrom(env: StorageEnv): StorageOptions {
  return {
    endpoint: env.STORAGE_ENDPOINT,
    region: env.STORAGE_REGION,
    bucket: env.STORAGE_BUCKET,
    accessKeyId: env.STORAGE_ACCESS_KEY_ID,
    secretAccessKey: env.STORAGE_SECRET_ACCESS_KEY,
  };
}

/**
 * One S3 client for MinIO and R2 alike.
 *
 * Path-style addressing (`host/bucket/key`, not `bucket.host/key`): MinIO on
 * localhost has no DNS name per bucket, and R2 accepts both, so the one style
 * that works everywhere is the one used everywhere.
 *
 * Short timeouts and one retry. The SDK's defaults wait long and retry three
 * times, which is right for a batch job and wrong for an HTTP request a
 * person is waiting on: with the storage down, the honest answer is a quick
 * 503, not a minute of silence.
 *
 * Creating the client opens no connection, which is what lets the api start
 * while the storage is down.
 */
export function createS3Client(options: StorageOptions): S3Client {
  return new S3Client({
    endpoint: options.endpoint,
    region: options.region,
    forcePathStyle: true,
    credentials: {
      accessKeyId: options.accessKeyId,
      secretAccessKey: options.secretAccessKey,
    },
    maxAttempts: 2,
    requestHandler: { connectionTimeout: 2_000, requestTimeout: 5_000 },
  });
}
