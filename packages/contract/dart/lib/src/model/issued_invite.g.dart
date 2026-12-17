// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'issued_invite.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$IssuedInviteCWProxy {
  IssuedInvite role(IssuedInviteRoleEnum role);

  IssuedInvite unitId(String? unitId);

  IssuedInvite id(String id);

  IssuedInvite email(String email);

  IssuedInvite expiresAt(DateTime expiresAt);

  IssuedInvite code(String code);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `IssuedInvite(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// IssuedInvite(...).copyWith(id: 12, name: "My name")
  /// ````
  IssuedInvite call({
    IssuedInviteRoleEnum role,
    String? unitId,
    String id,
    String email,
    DateTime expiresAt,
    String code,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfIssuedInvite.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfIssuedInvite.copyWith.fieldName(...)`
class _$IssuedInviteCWProxyImpl implements _$IssuedInviteCWProxy {
  const _$IssuedInviteCWProxyImpl(this._value);

  final IssuedInvite _value;

  @override
  IssuedInvite role(IssuedInviteRoleEnum role) => this(role: role);

  @override
  IssuedInvite unitId(String? unitId) => this(unitId: unitId);

  @override
  IssuedInvite id(String id) => this(id: id);

  @override
  IssuedInvite email(String email) => this(email: email);

  @override
  IssuedInvite expiresAt(DateTime expiresAt) => this(expiresAt: expiresAt);

  @override
  IssuedInvite code(String code) => this(code: code);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `IssuedInvite(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// IssuedInvite(...).copyWith(id: 12, name: "My name")
  /// ````
  IssuedInvite call({
    Object? role = const $CopyWithPlaceholder(),
    Object? unitId = const $CopyWithPlaceholder(),
    Object? id = const $CopyWithPlaceholder(),
    Object? email = const $CopyWithPlaceholder(),
    Object? expiresAt = const $CopyWithPlaceholder(),
    Object? code = const $CopyWithPlaceholder(),
  }) {
    return IssuedInvite(
      role: role == const $CopyWithPlaceholder()
          ? _value.role
          // ignore: cast_nullable_to_non_nullable
          : role as IssuedInviteRoleEnum,
      unitId: unitId == const $CopyWithPlaceholder()
          ? _value.unitId
          // ignore: cast_nullable_to_non_nullable
          : unitId as String?,
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      email: email == const $CopyWithPlaceholder()
          ? _value.email
          // ignore: cast_nullable_to_non_nullable
          : email as String,
      expiresAt: expiresAt == const $CopyWithPlaceholder()
          ? _value.expiresAt
          // ignore: cast_nullable_to_non_nullable
          : expiresAt as DateTime,
      code: code == const $CopyWithPlaceholder()
          ? _value.code
          // ignore: cast_nullable_to_non_nullable
          : code as String,
    );
  }
}

extension $IssuedInviteCopyWith on IssuedInvite {
  /// Returns a callable class that can be used as follows: `instanceOfIssuedInvite.copyWith(...)` or like so:`instanceOfIssuedInvite.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$IssuedInviteCWProxy get copyWith => _$IssuedInviteCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

IssuedInvite _$IssuedInviteFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('IssuedInvite', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const ['role', 'unitId', 'id', 'email', 'expiresAt', 'code'],
  );
  final val = IssuedInvite(
    role: $checkedConvert(
      'role',
      (v) => $enumDecode(
        _$IssuedInviteRoleEnumEnumMap,
        v,
        unknownValue: IssuedInviteRoleEnum.unknownDefaultOpenApi,
      ),
    ),
    unitId: $checkedConvert('unitId', (v) => v as String?),
    id: $checkedConvert('id', (v) => v as String),
    email: $checkedConvert('email', (v) => v as String),
    expiresAt: $checkedConvert('expiresAt', (v) => DateTime.parse(v as String)),
    code: $checkedConvert('code', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$IssuedInviteToJson(IssuedInvite instance) =>
    <String, dynamic>{
      'role': _$IssuedInviteRoleEnumEnumMap[instance.role]!,
      'unitId': instance.unitId,
      'id': instance.id,
      'email': instance.email,
      'expiresAt': instance.expiresAt.toIso8601String(),
      'code': instance.code,
    };

const _$IssuedInviteRoleEnumEnumMap = {
  IssuedInviteRoleEnum.technician: 'technician',
  IssuedInviteRoleEnum.resident: 'resident',
  IssuedInviteRoleEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};
