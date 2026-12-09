import {
  Body,
  Controller,
  Get,
  Headers,
  HttpStatus,
  Param,
  ParseUUIDPipe,
  Patch,
  Post,
  Query,
  Res,
} from '@nestjs/common';
import {
  ApiBadRequestResponse,
  ApiConflictResponse,
  ApiCreatedResponse,
  ApiForbiddenResponse,
  ApiHeader,
  ApiNotFoundResponse,
  ApiOkResponse,
  ApiPreconditionFailedResponse,
  ApiResponse,
  ApiTags,
  ApiUnauthorizedResponse,
  ApiUnprocessableEntityResponse,
} from '@nestjs/swagger';
import type { Response } from 'express';
import type { AuthenticatedUser } from '../auth/authenticated-request.js';
import { CurrentUser } from '../auth/current-user.decorator.js';
import { etagOf, requiredVersions } from '../common/concurrency/etag.js';
import { Roles } from '../auth/roles.decorator.js';
import { ProblemDetail } from '../common/problem/problem-detail.response.js';
import { CreateRequestEventDto } from './dto/create-request-event.dto.js';
import { CreateRequestDto } from './dto/create-request.dto.js';
import { ListRequestsQueryDto } from './dto/list-requests.dto.js';
import { RequestCounts, RequestCountsQueryDto } from './dto/request-counts.dto.js';
import { UpdateRequestDto } from './dto/update-request.dto.js';
import { MaintenanceRequest, MaintenanceRequestPage } from './dto/maintenance-request.response.js';
import { RequestsService } from './requests.service.js';

/** What the `ETag` header on a request says. */
const ETAG_HEADER = {
  ETag: {
    description: 'This version of the request. Send it back as `If-Match` to change it',
    schema: { type: 'string' },
  },
};

/**
 * Maintenance requests. Every role files and reads, so `@Roles` stands on
 * the PATCH alone; who sees which request is narrowed in the service, by the
 * query itself.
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

  /**
   * The requests this caller may see, newest first: a resident's own, a
   * technician's assigned and self-filed, all of them for a manager. The
   * filters narrow that set and never widen it.
   */
  @Get()
  @ApiOkResponse({ description: 'One page of requests, without their history', type: MaintenanceRequestPage })
  @ApiBadRequestResponse({ description: 'The cursor could not be read', type: ProblemDetail })
  @ApiUnprocessableEntityResponse({
    description: 'A query parameter failed validation; `errors` names it',
    type: ProblemDetail,
  })
  list(
    @Query() query: ListRequestsQueryDto,
    @CurrentUser() user: AuthenticatedUser,
  ): Promise<MaintenanceRequestPage> {
    return this.requests.list(query, user);
  }

  /**
   * The console's counters: how many requests still in work are overdue,
   * have nobody on them, or are urgent. Managers only: it is the manager's
   * screen, and a technician's own list is short enough to read.
   */
  // Declared before `GET :id`, or `summary` would be taken for an id.
  @Roles('manager')
  @Get('summary')
  @ApiOkResponse({ description: 'The counts, taken now', type: RequestCounts })
  @ApiForbiddenResponse({ description: 'Signed in, but not as a manager', type: ProblemDetail })
  @ApiUnprocessableEntityResponse({
    description: 'A query parameter failed validation; `errors` names it',
    type: ProblemDetail,
  })
  counts(
    @Query() query: RequestCountsQueryDto,
    @CurrentUser() user: AuthenticatedUser,
  ): Promise<RequestCounts> {
    return this.requests.counts(query, user);
  }

  /**
   * Move a request to another status, or comment on it. Safe to retry: a
   * second send with the same `clientEventId` writes nothing and answers
   * with the request as it is.
   */
  @Post(':id/events')
  @ApiCreatedResponse({
    description: 'The event was written; the request with its history',
    type: MaintenanceRequest,
    headers: ETAG_HEADER,
  })
  @ApiOkResponse({
    description:
      'This caller already sent this `clientEventId` for this request: the request, no new event',
    type: MaintenanceRequest,
    headers: ETAG_HEADER,
  })
  @ApiBadRequestResponse({ description: 'The id is not a uuid', type: ProblemDetail })
  @ApiNotFoundResponse({
    description: 'No such request among those this caller may see',
    type: ProblemDetail,
  })
  @ApiConflictResponse({
    description:
      'The move is refused. `code` says why: one of the transition rules ' +
      '(`same_status`, `cancelled_is_final`, `not_allowed_for_role`, `not_own_request`, ' +
      '`not_assignee`, `no_assignee`, `reason_required`), or `status_changed` when ' +
      'another change landed first',
    type: ProblemDetail,
  })
  @ApiUnprocessableEntityResponse({
    description:
      'The body failed validation, `toStatus` or `note` is missing or out of place, ' +
      'or the key was used for another request; `errors` names the field',
    type: ProblemDetail,
  })
  async addEvent(
    @Param('id', ParseUUIDPipe) id: string,
    @Body() dto: CreateRequestEventDto,
    @Res({ passthrough: true }) response: Response,
    @CurrentUser() user: AuthenticatedUser,
  ): Promise<MaintenanceRequest> {
    const { request, replayed } = await this.requests.addEvent(id, dto, user);

    if (replayed) {
      response.status(HttpStatus.OK);
    }

    response.setHeader('ETag', etagOf(request.updatedAt));
    return request;
  }

  /**
   * Assign, set the priority or the due date. Managers only, and only on the
   * version the caller read. The status is not here: it moves by events, and
   * by an assignment as a side effect.
   */
  @Roles('manager')
  @Patch(':id')
  @ApiHeader({
    name: 'If-Match',
    required: true,
    description: 'The `ETag` from the last read or change of this request',
  })
  @ApiOkResponse({
    description: 'The request after the change, with its history',
    type: MaintenanceRequest,
    headers: ETAG_HEADER,
  })
  @ApiBadRequestResponse({
    description: 'The id is not a uuid, or If-Match is not a list of entity tags',
    type: ProblemDetail,
  })
  @ApiForbiddenResponse({ description: 'Signed in, but not as a manager', type: ProblemDetail })
  @ApiNotFoundResponse({
    description: 'No such request in the caller’s organization',
    type: ProblemDetail,
  })
  @ApiConflictResponse({
    description:
      'The assignment is refused: `request_closed` on a done or cancelled request, ' +
      'or a transition rule by its `code`',
    type: ProblemDetail,
  })
  @ApiPreconditionFailedResponse({
    description: 'The request changed since that ETag was issued. Read it again and retry',
    type: ProblemDetail,
  })
  @ApiUnprocessableEntityResponse({
    description:
      'The body failed validation, changes nothing, or names somebody who is not a ' +
      'technician of this organization; `errors` names the field',
    type: ProblemDetail,
  })
  @ApiResponse({
    status: HttpStatus.PRECONDITION_REQUIRED,
    description: 'If-Match is missing, or is `*`, which names no version',
    type: ProblemDetail,
  })
  async update(
    @Param('id', ParseUUIDPipe) id: string,
    @Headers('if-match') ifMatch: string | undefined,
    @Body() dto: UpdateRequestDto,
    @Res({ passthrough: true }) response: Response,
    @CurrentUser() user: AuthenticatedUser,
  ): Promise<MaintenanceRequest> {
    const versions = requiredVersions(ifMatch);
    const request = await this.requests.update(id, dto, versions, user);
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
