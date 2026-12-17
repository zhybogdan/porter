// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'unit.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$UnitCWProxy {
  Unit id(String id);

  Unit propertyId(String propertyId);

  Unit label(String label);

  Unit createdAt(DateTime createdAt);

  Unit updatedAt(DateTime updatedAt);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Unit(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Unit(...).copyWith(id: 12, name: "My name")
  /// ````
  Unit call({
    String id,
    String propertyId,
    String label,
    DateTime createdAt,
    DateTime updatedAt,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfUnit.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfUnit.copyWith.fieldName(...)`
class _$UnitCWProxyImpl implements _$UnitCWProxy {
  const _$UnitCWProxyImpl(this._value);

  final Unit _value;

  @override
  Unit id(String id) => this(id: id);

  @override
  Unit propertyId(String propertyId) => this(propertyId: propertyId);

  @override
  Unit label(String label) => this(label: label);

  @override
  Unit createdAt(DateTime createdAt) => this(createdAt: createdAt);

  @override
  Unit updatedAt(DateTime updatedAt) => this(updatedAt: updatedAt);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Unit(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Unit(...).copyWith(id: 12, name: "My name")
  /// ````
  Unit call({
    Object? id = const $CopyWithPlaceholder(),
    Object? propertyId = const $CopyWithPlaceholder(),
    Object? label = const $CopyWithPlaceholder(),
    Object? createdAt = const $CopyWithPlaceholder(),
    Object? updatedAt = const $CopyWithPlaceholder(),
  }) {
    return Unit(
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      propertyId: propertyId == const $CopyWithPlaceholder()
          ? _value.propertyId
          // ignore: cast_nullable_to_non_nullable
          : propertyId as String,
      label: label == const $CopyWithPlaceholder()
          ? _value.label
          // ignore: cast_nullable_to_non_nullable
          : label as String,
      createdAt: createdAt == const $CopyWithPlaceholder()
          ? _value.createdAt
          // ignore: cast_nullable_to_non_nullable
          : createdAt as DateTime,
      updatedAt: updatedAt == const $CopyWithPlaceholder()
          ? _value.updatedAt
          // ignore: cast_nullable_to_non_nullable
          : updatedAt as DateTime,
    );
  }
}

extension $UnitCopyWith on Unit {
  /// Returns a callable class that can be used as follows: `instanceOfUnit.copyWith(...)` or like so:`instanceOfUnit.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$UnitCWProxy get copyWith => _$UnitCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Unit _$UnitFromJson(Map<String, dynamic> json) => $checkedCreate('Unit', json, (
  $checkedConvert,
) {
  $checkKeys(
    json,
    requiredKeys: const ['id', 'propertyId', 'label', 'createdAt', 'updatedAt'],
  );
  final val = Unit(
    id: $checkedConvert('id', (v) => v as String),
    propertyId: $checkedConvert('propertyId', (v) => v as String),
    label: $checkedConvert('label', (v) => v as String),
    createdAt: $checkedConvert('createdAt', (v) => DateTime.parse(v as String)),
    updatedAt: $checkedConvert('updatedAt', (v) => DateTime.parse(v as String)),
  );
  return val;
});

Map<String, dynamic> _$UnitToJson(Unit instance) => <String, dynamic>{
  'id': instance.id,
  'propertyId': instance.propertyId,
  'label': instance.label,
  'createdAt': instance.createdAt.toIso8601String(),
  'updatedAt': instance.updatedAt.toIso8601String(),
};
