// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'maintenance_request_page.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$MaintenanceRequestPageCWProxy {
  MaintenanceRequestPage items(List<MaintenanceRequestSummary> items);

  MaintenanceRequestPage nextCursor(String? nextCursor);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `MaintenanceRequestPage(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// MaintenanceRequestPage(...).copyWith(id: 12, name: "My name")
  /// ````
  MaintenanceRequestPage call({
    List<MaintenanceRequestSummary> items,
    String? nextCursor,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfMaintenanceRequestPage.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfMaintenanceRequestPage.copyWith.fieldName(...)`
class _$MaintenanceRequestPageCWProxyImpl
    implements _$MaintenanceRequestPageCWProxy {
  const _$MaintenanceRequestPageCWProxyImpl(this._value);

  final MaintenanceRequestPage _value;

  @override
  MaintenanceRequestPage items(List<MaintenanceRequestSummary> items) =>
      this(items: items);

  @override
  MaintenanceRequestPage nextCursor(String? nextCursor) =>
      this(nextCursor: nextCursor);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `MaintenanceRequestPage(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// MaintenanceRequestPage(...).copyWith(id: 12, name: "My name")
  /// ````
  MaintenanceRequestPage call({
    Object? items = const $CopyWithPlaceholder(),
    Object? nextCursor = const $CopyWithPlaceholder(),
  }) {
    return MaintenanceRequestPage(
      items: items == const $CopyWithPlaceholder()
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<MaintenanceRequestSummary>,
      nextCursor: nextCursor == const $CopyWithPlaceholder()
          ? _value.nextCursor
          // ignore: cast_nullable_to_non_nullable
          : nextCursor as String?,
    );
  }
}

extension $MaintenanceRequestPageCopyWith on MaintenanceRequestPage {
  /// Returns a callable class that can be used as follows: `instanceOfMaintenanceRequestPage.copyWith(...)` or like so:`instanceOfMaintenanceRequestPage.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$MaintenanceRequestPageCWProxy get copyWith =>
      _$MaintenanceRequestPageCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MaintenanceRequestPage _$MaintenanceRequestPageFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('MaintenanceRequestPage', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['items', 'nextCursor']);
  final val = MaintenanceRequestPage(
    items: $checkedConvert(
      'items',
      (v) => (v as List<dynamic>)
          .map(
            (e) =>
                MaintenanceRequestSummary.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
    ),
    nextCursor: $checkedConvert('nextCursor', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$MaintenanceRequestPageToJson(
  MaintenanceRequestPage instance,
) => <String, dynamic>{
  'items': instance.items.map((e) => e.toJson()).toList(),
  'nextCursor': instance.nextCursor,
};
