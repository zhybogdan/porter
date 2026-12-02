import { Module } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import type { Env } from '../config/env.js';
import { STORAGE_OPTIONS, storageOptionsFrom } from './storage.options.js';
import { StorageService } from './storage.service.js';

@Module({
  providers: [
    {
      provide: STORAGE_OPTIONS,
      inject: [ConfigService],
      useFactory: (config: ConfigService<Env, true>) =>
        storageOptionsFrom({
          STORAGE_ENDPOINT: config.get('STORAGE_ENDPOINT', { infer: true }),
          STORAGE_REGION: config.get('STORAGE_REGION', { infer: true }),
          STORAGE_BUCKET: config.get('STORAGE_BUCKET', { infer: true }),
          STORAGE_ACCESS_KEY_ID: config.get('STORAGE_ACCESS_KEY_ID', { infer: true }),
          STORAGE_SECRET_ACCESS_KEY: config.get('STORAGE_SECRET_ACCESS_KEY', { infer: true }),
        }),
    },
    StorageService,
  ],
  exports: [StorageService],
})
export class StorageModule {}
