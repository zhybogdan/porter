import { resolve } from 'node:path';
import { Module } from '@nestjs/common';
import { ConfigModule } from '@nestjs/config';
import { AttachmentsModule } from './attachments/attachments.module.js';
import { AuthModule } from './auth/auth.module.js';
import { validateEnv } from './config/env.js';
import { HealthModule } from './health/health.module.js';
import { InvitesModule } from './invites/invites.module.js';
import { PrismaModule } from './prisma/prisma.module.js';
import { PropertiesModule } from './properties/properties.module.js';
import { RequestsModule } from './requests/requests.module.js';
import { ResidenciesModule } from './residencies/residencies.module.js';
import { StorageModule } from './storage/storage.module.js';
import { UnitsModule } from './units/units.module.js';
import { UsersModule } from './users/users.module.js';

/**
 * One .env for the whole repository: compose reads the same file, so the api
 * and the database cannot drift to different credentials.
 *
 * The path is anchored to this module file, not to the working directory.
 * A relative '../../.env' was correct only when the process started inside
 * apps/api. Started from the repository root, as docker or CI would, it
 * pointed one level above the repository, the file was silently not found,
 * and validation then blamed DATABASE_URL instead of the path.
 */
const repositoryRoot = resolve(import.meta.dirname, '..', '..', '..');

@Module({
  imports: [
    ConfigModule.forRoot({
      isGlobal: true,
      envFilePath: [resolve(repositoryRoot, '.env')],
      // In production the platform injects real variables and no file exists.
      // Saying so explicitly beats relying on a missing file: a wrong path and
      // an absent one look identical otherwise.
      ignoreEnvFile: process.env.NODE_ENV === 'production',
      validate: validateEnv,
    }),
    PrismaModule,
    HealthModule,
    AuthModule,
    UsersModule,
    PropertiesModule,
    UnitsModule,
    ResidenciesModule,
    InvitesModule,
    RequestsModule,
    StorageModule,
    AttachmentsModule,
  ],
})
export class AppModule {}
