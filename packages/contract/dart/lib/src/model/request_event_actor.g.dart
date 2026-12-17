// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'request_event_actor.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RequestEventActorCWProxy {
  RequestEventActor role(UserRole role);

  RequestEventActor fullName(String fullName);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RequestEventActor(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RequestEventActor(...).copyWith(id: 12, name: "My name")
  /// ````
  RequestEventActor call({UserRole role, String fullName});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfRequestEventActor.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfRequestEventActor.copyWith.fieldName(...)`
class _$RequestEventActorCWProxyImpl implements _$RequestEventActorCWProxy {
  const _$RequestEventActorCWProxyImpl(this._value);

  final RequestEventActor _value;

  @override
  RequestEventActor role(UserRole role) => this(role: role);

  @override
  RequestEventActor fullName(String fullName) => this(fullName: fullName);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RequestEventActor(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RequestEventActor(...).copyWith(id: 12, name: "My name")
  /// ````
  RequestEventActor call({
    Object? role = const $CopyWithPlaceholder(),
    Object? fullName = const $CopyWithPlaceholder(),
  }) {
    return RequestEventActor(
      role: role == const $CopyWithPlaceholder()
          ? _value.role
          // ignore: cast_nullable_to_non_nullable
          : role as UserRole,
      fullName: fullName == const $CopyWithPlaceholder()
          ? _value.fullName
          // ignore: cast_nullable_to_non_nullable
          : fullName as String,
    );
  }
}

extension $RequestEventActorCopyWith on RequestEventActor {
  /// Returns a callable class that can be used as follows: `instanceOfRequestEventActor.copyWith(...)` or like so:`instanceOfRequestEventActor.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RequestEventActorCWProxy get copyWith =>
      _$RequestEventActorCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RequestEventActor _$RequestEventActorFromJson(Map<String, dynamic> json) =>
    $checkedCreate('RequestEventActor', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['role', 'fullName']);
      final val = RequestEventActor(
        role: $checkedConvert(
          'role',
          (v) => $enumDecode(
            _$UserRoleEnumMap,
            v,
            unknownValue: UserRole.unknownDefaultOpenApi,
          ),
        ),
        fullName: $checkedConvert('fullName', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$RequestEventActorToJson(RequestEventActor instance) =>
    <String, dynamic>{
      'role': _$UserRoleEnumMap[instance.role]!,
      'fullName': instance.fullName,
    };

const _$UserRoleEnumMap = {
  UserRole.manager: 'manager',
  UserRole.technician: 'technician',
  UserRole.resident: 'resident',
  UserRole.unknownDefaultOpenApi: 'unknown_default_open_api',
};
