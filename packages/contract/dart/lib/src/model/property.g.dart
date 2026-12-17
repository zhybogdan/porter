// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'property.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PropertyCWProxy {
  Property id(String id);

  Property name(String name);

  Property address(String address);

  Property timezone(String timezone);

  Property createdAt(DateTime createdAt);

  Property updatedAt(DateTime updatedAt);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Property(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Property(...).copyWith(id: 12, name: "My name")
  /// ````
  Property call({
    String id,
    String name,
    String address,
    String timezone,
    DateTime createdAt,
    DateTime updatedAt,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfProperty.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfProperty.copyWith.fieldName(...)`
class _$PropertyCWProxyImpl implements _$PropertyCWProxy {
  const _$PropertyCWProxyImpl(this._value);

  final Property _value;

  @override
  Property id(String id) => this(id: id);

  @override
  Property name(String name) => this(name: name);

  @override
  Property address(String address) => this(address: address);

  @override
  Property timezone(String timezone) => this(timezone: timezone);

  @override
  Property createdAt(DateTime createdAt) => this(createdAt: createdAt);

  @override
  Property updatedAt(DateTime updatedAt) => this(updatedAt: updatedAt);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Property(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Property(...).copyWith(id: 12, name: "My name")
  /// ````
  Property call({
    Object? id = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
    Object? address = const $CopyWithPlaceholder(),
    Object? timezone = const $CopyWithPlaceholder(),
    Object? createdAt = const $CopyWithPlaceholder(),
    Object? updatedAt = const $CopyWithPlaceholder(),
  }) {
    return Property(
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      name: name == const $CopyWithPlaceholder()
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String,
      address: address == const $CopyWithPlaceholder()
          ? _value.address
          // ignore: cast_nullable_to_non_nullable
          : address as String,
      timezone: timezone == const $CopyWithPlaceholder()
          ? _value.timezone
          // ignore: cast_nullable_to_non_nullable
          : timezone as String,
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

extension $PropertyCopyWith on Property {
  /// Returns a callable class that can be used as follows: `instanceOfProperty.copyWith(...)` or like so:`instanceOfProperty.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PropertyCWProxy get copyWith => _$PropertyCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Property _$PropertyFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('Property', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'name',
      'address',
      'timezone',
      'createdAt',
      'updatedAt',
    ],
  );
  final val = Property(
    id: $checkedConvert('id', (v) => v as String),
    name: $checkedConvert('name', (v) => v as String),
    address: $checkedConvert('address', (v) => v as String),
    timezone: $checkedConvert('timezone', (v) => v as String),
    createdAt: $checkedConvert('createdAt', (v) => DateTime.parse(v as String)),
    updatedAt: $checkedConvert('updatedAt', (v) => DateTime.parse(v as String)),
  );
  return val;
});

Map<String, dynamic> _$PropertyToJson(Property instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'address': instance.address,
  'timezone': instance.timezone,
  'createdAt': instance.createdAt.toIso8601String(),
  'updatedAt': instance.updatedAt.toIso8601String(),
};
