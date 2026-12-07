import { Body, Controller, Get, HttpCode, HttpStatus, Param, ParseUUIDPipe, Post } from '@nestjs/common';
import {
  ApiBadRequestResponse,
  ApiConflictResponse,
  ApiCreatedResponse,
  ApiNotFoundResponse,
  ApiOkResponse,
  ApiServiceUnavailableResponse,
  ApiTags,
  ApiUnauthorizedResponse,
  ApiUnprocessableEntityResponse,
} from '@nestjs/swagger';
import type { AuthenticatedUser } from '../auth/authenticated-request.js';
import { CurrentUser } from '../auth/current-user.decorator.js';
import { ProblemDetail } from '../common/problem/problem-detail.response.js';
import { AttachmentsService } from './attachments.service.js';
import { Attachment, AttachmentLink, PresignedUpload } from './dto/attachment.response.js';
import { PresignAttachmentDto } from './dto/presign-attachment.dto.js';

/**
 * Files of requests. Every role uploads and views; who may touch which file
 * follows from who may see its request, decided in the service.
 */
@ApiTags('attachments')
@ApiUnauthorizedResponse({
  description: 'Missing, malformed or expired access token',
  type: ProblemDetail,
})
@Controller('attachments')
export class AttachmentsController {
  constructor(private readonly attachments: AttachmentsService) {}

  /**
   * Announce a file and get a link to upload it straight to the storage.
   * The link accepts exactly the announced type and size, for five minutes.
   */
  @Post('presign')
  @ApiCreatedResponse({ description: 'A pending attachment and its upload link', type: PresignedUpload })
  @ApiUnprocessableEntityResponse({
    description:
      'The body failed validation: a type not allowed, a size over the limit, a request ' +
      'this caller cannot see, or an event of another request; `errors` names the field',
    type: ProblemDetail,
  })
  presign(
    @Body() dto: PresignAttachmentDto,
    @CurrentUser() user: AuthenticatedUser,
  ): Promise<PresignedUpload> {
    return this.attachments.presign(dto, user);
  }

  /** Say the upload is done. The api checks the storage before it believes it. */
  @Post(':id/confirm')
  @HttpCode(HttpStatus.OK)
  @ApiOkResponse({ description: 'The attachment, confirmed', type: Attachment })
  @ApiBadRequestResponse({ description: 'The id is not a uuid', type: ProblemDetail })
  @ApiNotFoundResponse({
    description: 'No such attachment uploaded by this caller',
    type: ProblemDetail,
  })
  @ApiConflictResponse({
    description:
      '`not_uploaded` when the storage has no file yet, `upload_mismatch` when the ' +
      'stored file differs from the announced type or size',
    type: ProblemDetail,
  })
  @ApiServiceUnavailableResponse({ description: 'The file storage is unavailable', type: ProblemDetail })
  confirm(
    @Param('id', ParseUUIDPipe) id: string,
    @CurrentUser() user: AuthenticatedUser,
  ): Promise<Attachment> {
    return this.attachments.confirm(id, user);
  }

  /** A link to view a confirmed file, valid for fifteen minutes. */
  @Get(':id/url')
  @ApiOkResponse({ description: 'A temporary read link', type: AttachmentLink })
  @ApiBadRequestResponse({ description: 'The id is not a uuid', type: ProblemDetail })
  @ApiNotFoundResponse({
    description:
      'No such confirmed attachment on a request this caller may see. Also the answer ' +
      'while it is still pending',
    type: ProblemDetail,
  })
  link(
    @Param('id', ParseUUIDPipe) id: string,
    @CurrentUser() user: AuthenticatedUser,
  ): Promise<AttachmentLink> {
    return this.attachments.link(id, user);
  }
}
