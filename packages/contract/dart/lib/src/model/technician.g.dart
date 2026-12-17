// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'technician.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$TechnicianCWProxy {
  Technician id(String id);

  Technician fullName(String fullName);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Technician(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Technician(...).copyWith(id: 12, name: "My name")
  /// ````
  Technician call({String id, String fullName});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfTechnician.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfTechnician.copyWith.fieldName(...)`
class _$TechnicianCWProxyImpl implements _$TechnicianCWProxy {
  const _$TechnicianCWProxyImpl(this._value);

  final Technician _value;

  @override
  Technician id(String id) => this(id: id);

  @override
  Technician fullName(String fullName) => this(fullName: fullName);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Technician(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Technician(...).copyWith(id: 12, name: "My name")
  /// ````
  Technician call({
    Object? id = const $CopyWithPlaceholder(),
    Object? fullName = const $CopyWithPlaceholder(),
  }) {
    return Technician(
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      fullName: fullName == const $CopyWithPlaceholder()
          ? _value.fullName
          // ignore: cast_nullable_to_non_nullable
          : fullName as String,
    );
  }
}

extension $TechnicianCopyWith on Technician {
  /// Returns a callable class that can be used as follows: `instanceOfTechnician.copyWith(...)` or like so:`instanceOfTechnician.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$TechnicianCWProxy get copyWith => _$TechnicianCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Technician _$TechnicianFromJson(Map<String, dynamic> json) =>
    $checkedCreate('Technician', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['id', 'fullName']);
      final val = Technician(
        id: $checkedConvert('id', (v) => v as String),
        fullName: $checkedConvert('fullName', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$TechnicianToJson(Technician instance) =>
    <String, dynamic>{'id': instance.id, 'fullName': instance.fullName};
