// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'property_page.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PropertyPageCWProxy {
  PropertyPage items(List<Property> items);

  PropertyPage nextCursor(String? nextCursor);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `PropertyPage(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// PropertyPage(...).copyWith(id: 12, name: "My name")
  /// ````
  PropertyPage call({List<Property> items, String? nextCursor});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfPropertyPage.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfPropertyPage.copyWith.fieldName(...)`
class _$PropertyPageCWProxyImpl implements _$PropertyPageCWProxy {
  const _$PropertyPageCWProxyImpl(this._value);

  final PropertyPage _value;

  @override
  PropertyPage items(List<Property> items) => this(items: items);

  @override
  PropertyPage nextCursor(String? nextCursor) => this(nextCursor: nextCursor);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `PropertyPage(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// PropertyPage(...).copyWith(id: 12, name: "My name")
  /// ````
  PropertyPage call({
    Object? items = const $CopyWithPlaceholder(),
    Object? nextCursor = const $CopyWithPlaceholder(),
  }) {
    return PropertyPage(
      items: items == const $CopyWithPlaceholder()
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<Property>,
      nextCursor: nextCursor == const $CopyWithPlaceholder()
          ? _value.nextCursor
          // ignore: cast_nullable_to_non_nullable
          : nextCursor as String?,
    );
  }
}

extension $PropertyPageCopyWith on PropertyPage {
  /// Returns a callable class that can be used as follows: `instanceOfPropertyPage.copyWith(...)` or like so:`instanceOfPropertyPage.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PropertyPageCWProxy get copyWith => _$PropertyPageCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PropertyPage _$PropertyPageFromJson(Map<String, dynamic> json) =>
    $checkedCreate('PropertyPage', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['items', 'nextCursor']);
      final val = PropertyPage(
        items: $checkedConvert(
          'items',
          (v) => (v as List<dynamic>)
              .map((e) => Property.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        nextCursor: $checkedConvert('nextCursor', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$PropertyPageToJson(PropertyPage instance) =>
    <String, dynamic>{
      'items': instance.items.map((e) => e.toJson()).toList(),
      'nextCursor': instance.nextCursor,
    };
