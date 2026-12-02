import { randomUUID } from 'node:crypto';
import {
  DeleteBucketCommand,
  DeleteObjectCommand,
  PutObjectCommand,
  type S3Client,
} from '@aws-sdk/client-s3';
import { HttpStatus, type HttpException, type INestApplication } from '@nestjs/common';
import { Test } from '@nestjs/testing';
import request from 'supertest';
import { afterAll, afterEach, beforeAll, describe, expect, it } from 'vitest';
import { AppModule } from '../app.module.js';
import { configureApp } from '../app.setup.js';
import { validateEnv } from '../config/env.js';
import { ensureBucket } from './bucket.js';
import {
  createS3Client,
  STORAGE_OPTIONS,
  type StorageOptions,
  storageOptionsFrom,
} from './storage.options.js';
import { StorageService } from './storage.service.js';

/** The options from `.env.test`: the real MinIO, the test bucket. */
const real: StorageOptions = storageOptionsFrom(validateEnv(process.env));

async function statusOf(promise: Promise<unknown>): Promise<number> {
  try {
    await promise;
  } catch (error) {
    return (error as HttpException).getStatus();
  }

  throw new Error('expected a throw');
}

describe('storage', () => {
  let client: S3Client;
  const keys: string[] = [];

  beforeAll(() => {
    client = createS3Client(real);
  });

  afterEach(async () => {
    for (const key of keys.splice(0)) {
      await client.send(new DeleteObjectCommand({ Bucket: real.bucket, Key: key }));
    }
  });

  afterAll(() => {
    client.destroy();
  });

  describe('against the real storage', () => {
    const storage = new StorageService(real);

    afterAll(() => {
      storage.onModuleDestroy();
    });

    it('tells the size and type of an object that is there, and null for one that is not', async () => {
      const key = `probe/${randomUUID()}.jpg`;
      keys.push(key);
      await client.send(
        new PutObjectCommand({
          Bucket: real.bucket,
          Key: key,
          Body: Buffer.alloc(1234, 7),
          ContentType: 'image/jpeg',
        }),
      );

      expect(await storage.stat(key)).toEqual({ sizeBytes: 1234, contentType: 'image/jpeg' });
      expect(await storage.stat(`probe/${randomUUID()}.jpg`)).toBeNull();
    });

    it('answers 503 when the storage refuses the key', async () => {
      const wrongKey = new StorageService({ ...real, secretAccessKey: 'not-the-secret' });

      // The storage answered (403), and it is still not the caller's fault.
      expect(await statusOf(wrongKey.stat('anything'))).toBe(HttpStatus.SERVICE_UNAVAILABLE);
      wrongKey.onModuleDestroy();
    });
  });

  describe('the bucket setup', () => {
    it('makes a missing bucket once and leaves an existing one alone', async () => {
      const bucket = `probe-${randomUUID().slice(0, 8)}-test`;

      try {
        expect(await ensureBucket(client, bucket)).toBe('created');
        expect(await ensureBucket(client, bucket)).toBe('existed');
      } finally {
        await client.send(new DeleteBucketCommand({ Bucket: bucket }));
      }
    });

    it('gives up on a storage that never answers instead of waiting forever', async () => {
      const nowhere = createS3Client({ ...real, endpoint: 'http://127.0.0.1:1' });

      await expect(ensureBucket(nowhere, 'any-test', { attempts: 2, delayMs: 10 })).rejects.toThrow();
      nowhere.destroy();
    });
  });

  describe('with the storage down', () => {
    let app: INestApplication;

    beforeAll(async () => {
      // Port 1: nothing listens there, so every connection is refused at
      // once. The rest of the app is real, database included.
      const moduleRef = await Test.createTestingModule({ imports: [AppModule] })
        .overrideProvider(STORAGE_OPTIONS)
        .useValue({ ...real, endpoint: 'http://127.0.0.1:1' } satisfies StorageOptions)
        .compile();

      app = configureApp(moduleRef.createNestApplication());
      await app.init();
    });

    afterAll(async () => {
      await app.close();
    });

    it('starts, and reports itself healthy: the storage is not what keeps it alive', async () => {
      const response = await request(app.getHttpServer() as Parameters<typeof request>[0])
        .get('/health')
        .expect(200);

      expect(response.body).toMatchObject({ status: 'ok', database: 'up' });
    });

    it('answers a storage call with a quick 503', async () => {
      const started = Date.now();

      expect(await statusOf(app.get(StorageService).stat('anything'))).toBe(
        HttpStatus.SERVICE_UNAVAILABLE,
      );
      // Quick: the short timeouts and the single retry, not the SDK's minute.
      expect(Date.now() - started).toBeLessThan(5_000);
    });
  });
});
