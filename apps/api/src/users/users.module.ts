import { Module } from '@nestjs/common';
import { MeController } from './me.controller.js';
import { TechniciansController } from './technicians.controller.js';
import { UsersService } from './users.service.js';

@Module({
  controllers: [MeController, TechniciansController],
  providers: [UsersService],
})
export class UsersModule {}
