import { Body, Controller, Get, HttpStatus, Param, ParseUUIDPipe, Post, Res } from '@nestjs/common';
import {
  ApiBadRequestResponse,
  ApiCreatedResponse,
  ApiNotFoundResponse,
  ApiOkResponse,
  ApiTags,
  ApiUnauthorizedResponse,
  ApiUnprocessableEntityResponse,
} from '@nestjs/swagger';
import type { Response } from 'express';
import type { AuthenticatedUser } from '../auth/authenticated-request.js';
import { CurrentUser } from '../auth/current-user.decorator.js';
import { etagOf } from '../common/concurrency/etag.js';
import { ProblemDetail } from '../common/problem/problem-detail.response.js';
import { CreateRequestDto } from './dto/create-request.dto.js';
import { MaintenanceRequest } from './dto/maintenance-request.response.js';
import { RequestsService } from './requests.service.js';

/** What the `ETag` header on a request says. */
const ETAG_HEADER = {
  ETag: {
    description: 'This version of the request. Send it back as `If-Match` to change it',
    schema: { type: 'string' },
  },
};

/**
 * Maintenance requests. No `@Roles`: every role files and reads, and who
 * sees which request is narrowed in the service, by the query itself.
 */
@ApiTags('requests')
@ApiUnauthorizedResponse({
  description: 'Missing, malformed or expired access token',
  type: ProblemDetail,
})
@Controller('requests')
export class RequestsController {
  constructor(private readonly requests: RequestsService) {}

  /**
   * File a request. Safe to retry: a second send with the same
   * `clientRequestId` is answered with the request the first one created.
   */
  @Post()
  @ApiCreatedResponse({
    description: 'The request created, with its first event',
    type: MaintenanceRequest,
    headers: ETAG_HEADER,
  })
  @ApiOkResponse({
    description:
      'This caller already sent this `clientRequestId`: the request it created, unchanged',
    type: MaintenanceRequest,
    headers: ETAG_HEADER,
  })
  @ApiUnprocessableEntityResponse({
    description:
      'The body failed validation, or names a building or unit this caller ' +
      'cannot file in; `errors` names the field',
    type: ProblemDetail,
  })
  async create(
    @Body() dto: CreateRequestDto,
    @Res({ passthrough: true }) response: Response,
    @CurrentUser() user: AuthenticatedUser,
  ): Promise<MaintenanceRequest> {
    const { request, replayed } = await this.requests.create(dto, user);

    // 200, not 201, on a replay: nothing was created by this call, and a
    // client that counts its 201s should not count this one.
    if (replayed) {
      response.status(HttpStatus.OK);
    }

    response.setHeader('ETag', etagOf(request.updatedAt));
    return request;
  }

  /** One request with its history. */
  @Get(':id')
  @ApiOkResponse({ description: 'The request', type: MaintenanceRequest, headers: ETAG_HEADER })
  @ApiBadRequestResponse({ description: 'The id is not a uuid', type: ProblemDetail })
  @ApiNotFoundResponse({
    description:
      'No such request among those this caller may see. Also the answer when ' +
      'it belongs to somebody else',
    type: ProblemDetail,
  })
  async byId(
    @Param('id', ParseUUIDPipe) id: string,
    @Res({ passthrough: true }) response: Response,
    @CurrentUser() user: AuthenticatedUser,
  ): Promise<MaintenanceRequest> {
    const request = await this.requests.byId(id, user);
    response.setHeader('ETag', etagOf(request.updatedAt));
    return request;
  }
}
