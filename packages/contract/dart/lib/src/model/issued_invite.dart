//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'issued_invite.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class IssuedInvite {
  /// Returns a new [IssuedInvite] instance.
  IssuedInvite({

    required  this.role,

    required  this.unitId,

    required  this.id,

    required  this.email,

    required  this.expiresAt,

    required  this.code,
  });

  @JsonKey(
    
    name: r'role',
    required: true,
    includeIfNull: false,
  unknownEnumValue: IssuedInviteRoleEnum.unknownDefaultOpenApi,
  )


  final IssuedInviteRoleEnum role;



  @JsonKey(
    
    name: r'unitId',
    required: true,
    includeIfNull: true,
  )


  final String? unitId;



  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'email',
    required: true,
    includeIfNull: false,
  )


  final String email;



  @JsonKey(
    
    name: r'expiresAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime expiresAt;



      /// Hand this to the person, as `POST /invites/{code}/accept`. Only its hash is stored, so it cannot be shown again: a lost code means a new invite.
  @JsonKey(
    
    name: r'code',
    required: true,
    includeIfNull: false,
  )


  final String code;





    @override
    bool operator ==(Object other) => identical(this, other) || other is IssuedInvite &&
      other.role == role &&
      other.unitId == unitId &&
      other.id == id &&
      other.email == email &&
      other.expiresAt == expiresAt &&
      other.code == code;

    @override
    int get hashCode =>
        role.hashCode +
        (unitId == null ? 0 : unitId.hashCode) +
        id.hashCode +
        email.hashCode +
        expiresAt.hashCode +
        code.hashCode;

  factory IssuedInvite.fromJson(Map<String, dynamic> json) => _$IssuedInviteFromJson(json);

  Map<String, dynamic> toJson() => _$IssuedInviteToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum IssuedInviteRoleEnum {
@JsonValue(r'technician')
technician(r'technician'),
@JsonValue(r'resident')
resident(r'resident'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const IssuedInviteRoleEnum(this.value);

final String value;

@override
String toString() => value;
}


