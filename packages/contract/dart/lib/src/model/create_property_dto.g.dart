// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_property_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CreatePropertyDtoCWProxy {
  CreatePropertyDto name(String name);

  CreatePropertyDto address(String address);

  CreatePropertyDto timezone(String timezone);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CreatePropertyDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CreatePropertyDto(...).copyWith(id: 12, name: "My name")
  /// ````
  CreatePropertyDto call({String name, String address, String timezone});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCreatePropertyDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCreatePropertyDto.copyWith.fieldName(...)`
class _$CreatePropertyDtoCWProxyImpl implements _$CreatePropertyDtoCWProxy {
  const _$CreatePropertyDtoCWProxyImpl(this._value);

  final CreatePropertyDto _value;

  @override
  CreatePropertyDto name(String name) => this(name: name);

  @override
  CreatePropertyDto address(String address) => this(address: address);

  @override
  CreatePropertyDto timezone(String timezone) => this(timezone: timezone);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CreatePropertyDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CreatePropertyDto(...).copyWith(id: 12, name: "My name")
  /// ````
  CreatePropertyDto call({
    Object? name = const $CopyWithPlaceholder(),
    Object? address = const $CopyWithPlaceholder(),
    Object? timezone = const $CopyWithPlaceholder(),
  }) {
    return CreatePropertyDto(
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
    );
  }
}

extension $CreatePropertyDtoCopyWith on CreatePropertyDto {
  /// Returns a callable class that can be used as follows: `instanceOfCreatePropertyDto.copyWith(...)` or like so:`instanceOfCreatePropertyDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CreatePropertyDtoCWProxy get copyWith =>
      _$CreatePropertyDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CreatePropertyDto _$CreatePropertyDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CreatePropertyDto', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['name', 'address', 'timezone']);
      final val = CreatePropertyDto(
        name: $checkedConvert('name', (v) => v as String),
        address: $checkedConvert('address', (v) => v as String),
        timezone: $checkedConvert('timezone', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$CreatePropertyDtoToJson(CreatePropertyDto instance) =>
    <String, dynamic>{
      'name': instance.name,
      'address': instance.address,
      'timezone': instance.timezone,
    };
