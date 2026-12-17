// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'unit_page.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$UnitPageCWProxy {
  UnitPage items(List<Unit> items);

  UnitPage nextCursor(String? nextCursor);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `UnitPage(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// UnitPage(...).copyWith(id: 12, name: "My name")
  /// ````
  UnitPage call({List<Unit> items, String? nextCursor});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfUnitPage.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfUnitPage.copyWith.fieldName(...)`
class _$UnitPageCWProxyImpl implements _$UnitPageCWProxy {
  const _$UnitPageCWProxyImpl(this._value);

  final UnitPage _value;

  @override
  UnitPage items(List<Unit> items) => this(items: items);

  @override
  UnitPage nextCursor(String? nextCursor) => this(nextCursor: nextCursor);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `UnitPage(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// UnitPage(...).copyWith(id: 12, name: "My name")
  /// ````
  UnitPage call({
    Object? items = const $CopyWithPlaceholder(),
    Object? nextCursor = const $CopyWithPlaceholder(),
  }) {
    return UnitPage(
      items: items == const $CopyWithPlaceholder()
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<Unit>,
      nextCursor: nextCursor == const $CopyWithPlaceholder()
          ? _value.nextCursor
          // ignore: cast_nullable_to_non_nullable
          : nextCursor as String?,
    );
  }
}

extension $UnitPageCopyWith on UnitPage {
  /// Returns a callable class that can be used as follows: `instanceOfUnitPage.copyWith(...)` or like so:`instanceOfUnitPage.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$UnitPageCWProxy get copyWith => _$UnitPageCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UnitPage _$UnitPageFromJson(Map<String, dynamic> json) =>
    $checkedCreate('UnitPage', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['items', 'nextCursor']);
      final val = UnitPage(
        items: $checkedConvert(
          'items',
          (v) => (v as List<dynamic>)
              .map((e) => Unit.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        nextCursor: $checkedConvert('nextCursor', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$UnitPageToJson(UnitPage instance) => <String, dynamic>{
  'items': instance.items.map((e) => e.toJson()).toList(),
  'nextCursor': instance.nextCursor,
};
