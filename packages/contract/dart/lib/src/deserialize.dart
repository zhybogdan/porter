import 'package:porter_api/src/model/accept_invite_dto.dart';
import 'package:porter_api/src/model/attachment.dart';
import 'package:porter_api/src/model/attachment_link.dart';
import 'package:porter_api/src/model/create_invite_dto.dart';
import 'package:porter_api/src/model/create_property_dto.dart';
import 'package:porter_api/src/model/create_request_dto.dart';
import 'package:porter_api/src/model/create_request_event_dto.dart';
import 'package:porter_api/src/model/create_unit_dto.dart';
import 'package:porter_api/src/model/health_report.dart';
import 'package:porter_api/src/model/issued_invite.dart';
import 'package:porter_api/src/model/login_dto.dart';
import 'package:porter_api/src/model/maintenance_request.dart';
import 'package:porter_api/src/model/maintenance_request_event.dart';
import 'package:porter_api/src/model/maintenance_request_page.dart';
import 'package:porter_api/src/model/maintenance_request_summary.dart';
import 'package:porter_api/src/model/move_in_dto.dart';
import 'package:porter_api/src/model/presign_attachment_dto.dart';
import 'package:porter_api/src/model/presigned_upload.dart';
import 'package:porter_api/src/model/problem_detail.dart';
import 'package:porter_api/src/model/problem_field_error.dart';
import 'package:porter_api/src/model/profile.dart';
import 'package:porter_api/src/model/property.dart';
import 'package:porter_api/src/model/property_page.dart';
import 'package:porter_api/src/model/refresh_token_dto.dart';
import 'package:porter_api/src/model/request_counts.dart';
import 'package:porter_api/src/model/request_event_actor.dart';
import 'package:porter_api/src/model/residency.dart';
import 'package:porter_api/src/model/technician.dart';
import 'package:porter_api/src/model/technician_list.dart';
import 'package:porter_api/src/model/token_pair.dart';
import 'package:porter_api/src/model/unit.dart';
import 'package:porter_api/src/model/unit_page.dart';
import 'package:porter_api/src/model/update_property_dto.dart';
import 'package:porter_api/src/model/update_request_dto.dart';
import 'package:porter_api/src/model/upload_instructions.dart';

final _regList = RegExp(r'^List<(.*)>$');
final _regSet = RegExp(r'^Set<(.*)>$');
final _regMap = RegExp(r'^Map<String,(.*)>$');

  ReturnType deserialize<ReturnType, BaseType>(dynamic value, String targetType, {bool growable= true}) {
      switch (targetType) {
        case 'String':
          return '$value' as ReturnType;
        case 'int':
          return (value is int ? value : int.parse('$value')) as ReturnType;
        case 'bool':
          if (value is bool) {
            return value as ReturnType;
          }
          final valueString = '$value'.toLowerCase();
          return (valueString == 'true' || valueString == '1') as ReturnType;
        case 'double':
          return (value is double ? value : double.parse('$value')) as ReturnType;
        case 'AcceptInviteDto':
          return AcceptInviteDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'Attachment':
          return Attachment.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AttachmentLink':
          return AttachmentLink.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CreateInviteDto':
          return CreateInviteDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CreatePropertyDto':
          return CreatePropertyDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CreateRequestDto':
          return CreateRequestDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CreateRequestEventDto':
          return CreateRequestEventDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CreateUnitDto':
          return CreateUnitDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'HealthReport':
          return HealthReport.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'IssuedInvite':
          return IssuedInvite.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'LoginDto':
          return LoginDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'MaintenanceRequest':
          return MaintenanceRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'MaintenanceRequestEvent':
          return MaintenanceRequestEvent.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'MaintenanceRequestPage':
          return MaintenanceRequestPage.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'MaintenanceRequestSummary':
          return MaintenanceRequestSummary.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'MoveInDto':
          return MoveInDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PresignAttachmentDto':
          return PresignAttachmentDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PresignedUpload':
          return PresignedUpload.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ProblemDetail':
          return ProblemDetail.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ProblemFieldError':
          return ProblemFieldError.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'Profile':
          return Profile.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'Property':
          return Property.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PropertyPage':
          return PropertyPage.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'RefreshTokenDto':
          return RefreshTokenDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'RequestCounts':
          return RequestCounts.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'RequestEventActor':
          return RequestEventActor.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'Residency':
          return Residency.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'Technician':
          return Technician.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'TechnicianList':
          return TechnicianList.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'TokenPair':
          return TokenPair.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'Unit':
          return Unit.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'UnitPage':
          return UnitPage.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'UpdatePropertyDto':
          return UpdatePropertyDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'UpdateRequestDto':
          return UpdateRequestDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'UploadInstructions':
          return UploadInstructions.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'UserRole':
          
          
        default:
          RegExpMatch? match;

          if (value is List && (match = _regList.firstMatch(targetType)) != null) {
            targetType = match![1]!; // ignore: parameter_assignments
            return value
              .map<BaseType>((dynamic v) => deserialize<BaseType, BaseType>(v, targetType, growable: growable))
              .toList(growable: growable) as ReturnType;
          }
          if (value is Set && (match = _regSet.firstMatch(targetType)) != null) {
            targetType = match![1]!; // ignore: parameter_assignments
            return value
              .map<BaseType>((dynamic v) => deserialize<BaseType, BaseType>(v, targetType, growable: growable))
              .toSet() as ReturnType;
          }
          if (value is Map && (match = _regMap.firstMatch(targetType)) != null) {
            targetType = match![1]!.trim(); // ignore: parameter_assignments
            return Map<String, BaseType>.fromIterables(
              value.keys as Iterable<String>,
              value.values.map((dynamic v) => deserialize<BaseType, BaseType>(v, targetType, growable: growable)),
            ) as ReturnType;
          }
          break;
    }
    throw Exception('Cannot deserialize');
  }