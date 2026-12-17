// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_unit_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CreateUnitDtoCWProxy {
  CreateUnitDto label(String label);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CreateUnitDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CreateUnitDto(...).copyWith(id: 12, name: "My name")
  /// ````
  CreateUnitDto call({String label});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCreateUnitDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCreateUnitDto.copyWith.fieldName(...)`
class _$CreateUnitDtoCWProxyImpl implements _$CreateUnitDtoCWProxy {
  const _$CreateUnitDtoCWProxyImpl(this._value);

  final CreateUnitDto _value;

  @override
  CreateUnitDto label(String label) => this(label: label);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CreateUnitDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CreateUnitDto(...).copyWith(id: 12, name: "My name")
  /// ````
  CreateUnitDto call({Object? label = const $CopyWithPlaceholder()}) {
    return CreateUnitDto(
      label: label == const $CopyWithPlaceholder()
          ? _value.label
          // ignore: cast_nullable_to_non_nullable
          : label as String,
    );
  }
}

extension $CreateUnitDtoCopyWith on CreateUnitDto {
  /// Returns a callable class that can be used as follows: `instanceOfCreateUnitDto.copyWith(...)` or like so:`instanceOfCreateUnitDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CreateUnitDtoCWProxy get copyWith => _$CreateUnitDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CreateUnitDto _$CreateUnitDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CreateUnitDto', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['label']);
      final val = CreateUnitDto(
        label: $checkedConvert('label', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$CreateUnitDtoToJson(CreateUnitDto instance) =>
    <String, dynamic>{'label': instance.label};
