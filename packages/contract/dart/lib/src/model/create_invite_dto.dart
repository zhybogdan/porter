//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'create_invite_dto.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CreateInviteDto {
  /// Returns a new [CreateInviteDto] instance.
  CreateInviteDto({

    required  this.role,

    required  this.email,

     this.unitId,
  });

      /// What the new account may do.
  @JsonKey(
    
    name: r'role',
    required: true,
    includeIfNull: false,
  unknownEnumValue: CreateInviteDtoRoleEnum.unknownDefaultOpenApi,
  )


  final CreateInviteDtoRoleEnum role;



      /// Who the account is for. The person accepting cannot change it.
  @JsonKey(
    
    name: r'email',
    required: true,
    includeIfNull: false,
  )


  final String email;



      /// For a resident: the unit they move into when they accept.
  @JsonKey(
    
    name: r'unitId',
    required: false,
    includeIfNull: false,
  )


  final String? unitId;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CreateInviteDto &&
      other.role == role &&
      other.email == email &&
      other.unitId == unitId;

    @override
    int get hashCode =>
        role.hashCode +
        email.hashCode +
        unitId.hashCode;

  factory CreateInviteDto.fromJson(Map<String, dynamic> json) => _$CreateInviteDtoFromJson(json);

  Map<String, dynamic> toJson() => _$CreateInviteDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

/// What the new account may do.
enum CreateInviteDtoRoleEnum {
@JsonValue(r'technician')
technician(r'technician'),
@JsonValue(r'resident')
resident(r'resident'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const CreateInviteDtoRoleEnum(this.value);

final String value;

@override
String toString() => value;
}


