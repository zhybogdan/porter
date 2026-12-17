// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'accept_invite_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AcceptInviteDtoCWProxy {
  AcceptInviteDto fullName(String fullName);

  AcceptInviteDto password(String password);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AcceptInviteDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AcceptInviteDto(...).copyWith(id: 12, name: "My name")
  /// ````
  AcceptInviteDto call({String fullName, String password});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfAcceptInviteDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfAcceptInviteDto.copyWith.fieldName(...)`
class _$AcceptInviteDtoCWProxyImpl implements _$AcceptInviteDtoCWProxy {
  const _$AcceptInviteDtoCWProxyImpl(this._value);

  final AcceptInviteDto _value;

  @override
  AcceptInviteDto fullName(String fullName) => this(fullName: fullName);

  @override
  AcceptInviteDto password(String password) => this(password: password);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AcceptInviteDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AcceptInviteDto(...).copyWith(id: 12, name: "My name")
  /// ````
  AcceptInviteDto call({
    Object? fullName = const $CopyWithPlaceholder(),
    Object? password = const $CopyWithPlaceholder(),
  }) {
    return AcceptInviteDto(
      fullName: fullName == const $CopyWithPlaceholder()
          ? _value.fullName
          // ignore: cast_nullable_to_non_nullable
          : fullName as String,
      password: password == const $CopyWithPlaceholder()
          ? _value.password
          // ignore: cast_nullable_to_non_nullable
          : password as String,
    );
  }
}

extension $AcceptInviteDtoCopyWith on AcceptInviteDto {
  /// Returns a callable class that can be used as follows: `instanceOfAcceptInviteDto.copyWith(...)` or like so:`instanceOfAcceptInviteDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AcceptInviteDtoCWProxy get copyWith => _$AcceptInviteDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AcceptInviteDto _$AcceptInviteDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AcceptInviteDto', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['fullName', 'password']);
      final val = AcceptInviteDto(
        fullName: $checkedConvert('fullName', (v) => v as String),
        password: $checkedConvert('password', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$AcceptInviteDtoToJson(AcceptInviteDto instance) =>
    <String, dynamic>{
      'fullName': instance.fullName,
      'password': instance.password,
    };
