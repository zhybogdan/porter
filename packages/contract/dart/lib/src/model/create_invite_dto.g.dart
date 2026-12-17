// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_invite_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CreateInviteDtoCWProxy {
  CreateInviteDto role(CreateInviteDtoRoleEnum role);

  CreateInviteDto email(String email);

  CreateInviteDto unitId(String? unitId);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CreateInviteDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CreateInviteDto(...).copyWith(id: 12, name: "My name")
  /// ````
  CreateInviteDto call({
    CreateInviteDtoRoleEnum role,
    String email,
    String? unitId,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCreateInviteDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCreateInviteDto.copyWith.fieldName(...)`
class _$CreateInviteDtoCWProxyImpl implements _$CreateInviteDtoCWProxy {
  const _$CreateInviteDtoCWProxyImpl(this._value);

  final CreateInviteDto _value;

  @override
  CreateInviteDto role(CreateInviteDtoRoleEnum role) => this(role: role);

  @override
  CreateInviteDto email(String email) => this(email: email);

  @override
  CreateInviteDto unitId(String? unitId) => this(unitId: unitId);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CreateInviteDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CreateInviteDto(...).copyWith(id: 12, name: "My name")
  /// ````
  CreateInviteDto call({
    Object? role = const $CopyWithPlaceholder(),
    Object? email = const $CopyWithPlaceholder(),
    Object? unitId = const $CopyWithPlaceholder(),
  }) {
    return CreateInviteDto(
      role: role == const $CopyWithPlaceholder()
          ? _value.role
          // ignore: cast_nullable_to_non_nullable
          : role as CreateInviteDtoRoleEnum,
      email: email == const $CopyWithPlaceholder()
          ? _value.email
          // ignore: cast_nullable_to_non_nullable
          : email as String,
      unitId: unitId == const $CopyWithPlaceholder()
          ? _value.unitId
          // ignore: cast_nullable_to_non_nullable
          : unitId as String?,
    );
  }
}

extension $CreateInviteDtoCopyWith on CreateInviteDto {
  /// Returns a callable class that can be used as follows: `instanceOfCreateInviteDto.copyWith(...)` or like so:`instanceOfCreateInviteDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CreateInviteDtoCWProxy get copyWith => _$CreateInviteDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CreateInviteDto _$CreateInviteDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CreateInviteDto', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['role', 'email']);
      final val = CreateInviteDto(
        role: $checkedConvert(
          'role',
          (v) => $enumDecode(
            _$CreateInviteDtoRoleEnumEnumMap,
            v,
            unknownValue: CreateInviteDtoRoleEnum.unknownDefaultOpenApi,
          ),
        ),
        email: $checkedConvert('email', (v) => v as String),
        unitId: $checkedConvert('unitId', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$CreateInviteDtoToJson(CreateInviteDto instance) =>
    <String, dynamic>{
      'role': _$CreateInviteDtoRoleEnumEnumMap[instance.role]!,
      'email': instance.email,
      'unitId': ?instance.unitId,
    };

const _$CreateInviteDtoRoleEnumEnumMap = {
  CreateInviteDtoRoleEnum.technician: 'technician',
  CreateInviteDtoRoleEnum.resident: 'resident',
  CreateInviteDtoRoleEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};
