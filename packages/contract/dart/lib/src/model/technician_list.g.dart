// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'technician_list.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$TechnicianListCWProxy {
  TechnicianList items(List<Technician> items);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `TechnicianList(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// TechnicianList(...).copyWith(id: 12, name: "My name")
  /// ````
  TechnicianList call({List<Technician> items});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfTechnicianList.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfTechnicianList.copyWith.fieldName(...)`
class _$TechnicianListCWProxyImpl implements _$TechnicianListCWProxy {
  const _$TechnicianListCWProxyImpl(this._value);

  final TechnicianList _value;

  @override
  TechnicianList items(List<Technician> items) => this(items: items);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `TechnicianList(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// TechnicianList(...).copyWith(id: 12, name: "My name")
  /// ````
  TechnicianList call({Object? items = const $CopyWithPlaceholder()}) {
    return TechnicianList(
      items: items == const $CopyWithPlaceholder()
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<Technician>,
    );
  }
}

extension $TechnicianListCopyWith on TechnicianList {
  /// Returns a callable class that can be used as follows: `instanceOfTechnicianList.copyWith(...)` or like so:`instanceOfTechnicianList.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$TechnicianListCWProxy get copyWith => _$TechnicianListCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TechnicianList _$TechnicianListFromJson(Map<String, dynamic> json) =>
    $checkedCreate('TechnicianList', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['items']);
      final val = TechnicianList(
        items: $checkedConvert(
          'items',
          (v) => (v as List<dynamic>)
              .map((e) => Technician.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$TechnicianListToJson(TechnicianList instance) =>
    <String, dynamic>{'items': instance.items.map((e) => e.toJson()).toList()};
