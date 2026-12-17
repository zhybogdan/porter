// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'residency.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ResidencyCWProxy {
  Residency movedOutAt(DateTime? movedOutAt);

  Residency id(String id);

  Residency unitId(String unitId);

  Residency userId(String userId);

  Residency movedInAt(DateTime movedInAt);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Residency(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Residency(...).copyWith(id: 12, name: "My name")
  /// ````
  Residency call({
    DateTime? movedOutAt,
    String id,
    String unitId,
    String userId,
    DateTime movedInAt,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfResidency.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfResidency.copyWith.fieldName(...)`
class _$ResidencyCWProxyImpl implements _$ResidencyCWProxy {
  const _$ResidencyCWProxyImpl(this._value);

  final Residency _value;

  @override
  Residency movedOutAt(DateTime? movedOutAt) => this(movedOutAt: movedOutAt);

  @override
  Residency id(String id) => this(id: id);

  @override
  Residency unitId(String unitId) => this(unitId: unitId);

  @override
  Residency userId(String userId) => this(userId: userId);

  @override
  Residency movedInAt(DateTime movedInAt) => this(movedInAt: movedInAt);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Residency(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Residency(...).copyWith(id: 12, name: "My name")
  /// ````
  Residency call({
    Object? movedOutAt = const $CopyWithPlaceholder(),
    Object? id = const $CopyWithPlaceholder(),
    Object? unitId = const $CopyWithPlaceholder(),
    Object? userId = const $CopyWithPlaceholder(),
    Object? movedInAt = const $CopyWithPlaceholder(),
  }) {
    return Residency(
      movedOutAt: movedOutAt == const $CopyWithPlaceholder()
          ? _value.movedOutAt
          // ignore: cast_nullable_to_non_nullable
          : movedOutAt as DateTime?,
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      unitId: unitId == const $CopyWithPlaceholder()
          ? _value.unitId
          // ignore: cast_nullable_to_non_nullable
          : unitId as String,
      userId: userId == const $CopyWithPlaceholder()
          ? _value.userId
          // ignore: cast_nullable_to_non_nullable
          : userId as String,
      movedInAt: movedInAt == const $CopyWithPlaceholder()
          ? _value.movedInAt
          // ignore: cast_nullable_to_non_nullable
          : movedInAt as DateTime,
    );
  }
}

extension $ResidencyCopyWith on Residency {
  /// Returns a callable class that can be used as follows: `instanceOfResidency.copyWith(...)` or like so:`instanceOfResidency.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ResidencyCWProxy get copyWith => _$ResidencyCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Residency _$ResidencyFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('Residency', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const ['movedOutAt', 'id', 'unitId', 'userId', 'movedInAt'],
  );
  final val = Residency(
    movedOutAt: $checkedConvert(
      'movedOutAt',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
    id: $checkedConvert('id', (v) => v as String),
    unitId: $checkedConvert('unitId', (v) => v as String),
    userId: $checkedConvert('userId', (v) => v as String),
    movedInAt: $checkedConvert('movedInAt', (v) => DateTime.parse(v as String)),
  );
  return val;
});

Map<String, dynamic> _$ResidencyToJson(Residency instance) => <String, dynamic>{
  'movedOutAt': instance.movedOutAt?.toIso8601String(),
  'id': instance.id,
  'unitId': instance.unitId,
  'userId': instance.userId,
  'movedInAt': instance.movedInAt.toIso8601String(),
};
