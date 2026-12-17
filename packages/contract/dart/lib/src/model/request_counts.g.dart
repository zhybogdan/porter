// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'request_counts.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RequestCountsCWProxy {
  RequestCounts active(num active);

  RequestCounts overdue(num overdue);

  RequestCounts unassigned(num unassigned);

  RequestCounts urgent(num urgent);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RequestCounts(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RequestCounts(...).copyWith(id: 12, name: "My name")
  /// ````
  RequestCounts call({num active, num overdue, num unassigned, num urgent});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfRequestCounts.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfRequestCounts.copyWith.fieldName(...)`
class _$RequestCountsCWProxyImpl implements _$RequestCountsCWProxy {
  const _$RequestCountsCWProxyImpl(this._value);

  final RequestCounts _value;

  @override
  RequestCounts active(num active) => this(active: active);

  @override
  RequestCounts overdue(num overdue) => this(overdue: overdue);

  @override
  RequestCounts unassigned(num unassigned) => this(unassigned: unassigned);

  @override
  RequestCounts urgent(num urgent) => this(urgent: urgent);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RequestCounts(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RequestCounts(...).copyWith(id: 12, name: "My name")
  /// ````
  RequestCounts call({
    Object? active = const $CopyWithPlaceholder(),
    Object? overdue = const $CopyWithPlaceholder(),
    Object? unassigned = const $CopyWithPlaceholder(),
    Object? urgent = const $CopyWithPlaceholder(),
  }) {
    return RequestCounts(
      active: active == const $CopyWithPlaceholder()
          ? _value.active
          // ignore: cast_nullable_to_non_nullable
          : active as num,
      overdue: overdue == const $CopyWithPlaceholder()
          ? _value.overdue
          // ignore: cast_nullable_to_non_nullable
          : overdue as num,
      unassigned: unassigned == const $CopyWithPlaceholder()
          ? _value.unassigned
          // ignore: cast_nullable_to_non_nullable
          : unassigned as num,
      urgent: urgent == const $CopyWithPlaceholder()
          ? _value.urgent
          // ignore: cast_nullable_to_non_nullable
          : urgent as num,
    );
  }
}

extension $RequestCountsCopyWith on RequestCounts {
  /// Returns a callable class that can be used as follows: `instanceOfRequestCounts.copyWith(...)` or like so:`instanceOfRequestCounts.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RequestCountsCWProxy get copyWith => _$RequestCountsCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RequestCounts _$RequestCountsFromJson(Map<String, dynamic> json) =>
    $checkedCreate('RequestCounts', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['active', 'overdue', 'unassigned', 'urgent'],
      );
      final val = RequestCounts(
        active: $checkedConvert('active', (v) => v as num),
        overdue: $checkedConvert('overdue', (v) => v as num),
        unassigned: $checkedConvert('unassigned', (v) => v as num),
        urgent: $checkedConvert('urgent', (v) => v as num),
      );
      return val;
    });

Map<String, dynamic> _$RequestCountsToJson(RequestCounts instance) =>
    <String, dynamic>{
      'active': instance.active,
      'overdue': instance.overdue,
      'unassigned': instance.unassigned,
      'urgent': instance.urgent,
    };
