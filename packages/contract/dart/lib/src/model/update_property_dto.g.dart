// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_property_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$UpdatePropertyDtoCWProxy {
  UpdatePropertyDto name(String? name);

  UpdatePropertyDto address(String? address);

  UpdatePropertyDto timezone(String? timezone);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `UpdatePropertyDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// UpdatePropertyDto(...).copyWith(id: 12, name: "My name")
  /// ````
  UpdatePropertyDto call({String? name, String? address, String? timezone});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfUpdatePropertyDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfUpdatePropertyDto.copyWith.fieldName(...)`
class _$UpdatePropertyDtoCWProxyImpl implements _$UpdatePropertyDtoCWProxy {
  const _$UpdatePropertyDtoCWProxyImpl(this._value);

  final UpdatePropertyDto _value;

  @override
  UpdatePropertyDto name(String? name) => this(name: name);

  @override
  UpdatePropertyDto address(String? address) => this(address: address);

  @override
  UpdatePropertyDto timezone(String? timezone) => this(timezone: timezone);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `UpdatePropertyDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// UpdatePropertyDto(...).copyWith(id: 12, name: "My name")
  /// ````
  UpdatePropertyDto call({
    Object? name = const $CopyWithPlaceholder(),
    Object? address = const $CopyWithPlaceholder(),
    Object? timezone = const $CopyWithPlaceholder(),
  }) {
    return UpdatePropertyDto(
      name: name == const $CopyWithPlaceholder()
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String?,
      address: address == const $CopyWithPlaceholder()
          ? _value.address
          // ignore: cast_nullable_to_non_nullable
          : address as String?,
      timezone: timezone == const $CopyWithPlaceholder()
          ? _value.timezone
          // ignore: cast_nullable_to_non_nullable
          : timezone as String?,
    );
  }
}

extension $UpdatePropertyDtoCopyWith on UpdatePropertyDto {
  /// Returns a callable class that can be used as follows: `instanceOfUpdatePropertyDto.copyWith(...)` or like so:`instanceOfUpdatePropertyDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$UpdatePropertyDtoCWProxy get copyWith =>
      _$UpdatePropertyDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UpdatePropertyDto _$UpdatePropertyDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('UpdatePropertyDto', json, ($checkedConvert) {
      final val = UpdatePropertyDto(
        name: $checkedConvert('name', (v) => v as String?),
        address: $checkedConvert('address', (v) => v as String?),
        timezone: $checkedConvert('timezone', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$UpdatePropertyDtoToJson(UpdatePropertyDto instance) =>
    <String, dynamic>{
      'name': ?instance.name,
      'address': ?instance.address,
      'timezone': ?instance.timezone,
    };
