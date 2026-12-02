import { Controller, Get } from '@nestjs/common';
import {
  ApiForbiddenResponse,
  ApiOkResponse,
  ApiTags,
  ApiUnauthorizedResponse,
} from '@nestjs/swagger';
import { Roles } from '../auth/roles.decorator.js';
import { ProblemDetail } from '../common/problem/problem-detail.response.js';
import { TechnicianList } from './dto/technician.response.js';
import { UsersService } from './users.service.js';

/**
 * The people a manager can assign a request to.
 *
 * A path of its own rather than `GET /users?role=technician` (decided
 * 02.12.2026). A `/users` with a filter promises every person in the company
 * and relies on the filter to say otherwise; one missed check and residents'
 * names come out with it. A path that can only ever return technicians
 * cannot be widened by accident.
 */
@ApiTags('technicians')
@ApiUnauthorizedResponse({
  description: 'Missing, malformed or expired access token',
  type: ProblemDetail,
})
@Controller('technicians')
export class TechniciansController {
  constructor(private readonly users: UsersService) {}

  /**
   * Every technician of the caller's organization, by name. Not paged: a
   * company has a handful, and the form shows them all in one list.
   */
  @Roles('manager')
  @Get()
  @ApiOkResponse({ description: 'The technicians, by name', type: TechnicianList })
  @ApiForbiddenResponse({ description: 'Signed in, but not as a manager', type: ProblemDetail })
  list(): Promise<TechnicianList> {
    return this.users.technicians();
  }
}
