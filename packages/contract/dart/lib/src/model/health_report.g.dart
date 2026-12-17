// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'health_report.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$HealthReportCWProxy {
  HealthReport status(HealthReportStatusEnum status);

  HealthReport database(HealthReportDatabaseEnum database);

  HealthReport uptimeSeconds(num uptimeSeconds);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `HealthReport(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// HealthReport(...).copyWith(id: 12, name: "My name")
  /// ````
  HealthReport call({
    HealthReportStatusEnum status,
    HealthReportDatabaseEnum database,
    num uptimeSeconds,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfHealthReport.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfHealthReport.copyWith.fieldName(...)`
class _$HealthReportCWProxyImpl implements _$HealthReportCWProxy {
  const _$HealthReportCWProxyImpl(this._value);

  final HealthReport _value;

  @override
  HealthReport status(HealthReportStatusEnum status) => this(status: status);

  @override
  HealthReport database(HealthReportDatabaseEnum database) =>
      this(database: database);

  @override
  HealthReport uptimeSeconds(num uptimeSeconds) =>
      this(uptimeSeconds: uptimeSeconds);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `HealthReport(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// HealthReport(...).copyWith(id: 12, name: "My name")
  /// ````
  HealthReport call({
    Object? status = const $CopyWithPlaceholder(),
    Object? database = const $CopyWithPlaceholder(),
    Object? uptimeSeconds = const $CopyWithPlaceholder(),
  }) {
    return HealthReport(
      status: status == const $CopyWithPlaceholder()
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as HealthReportStatusEnum,
      database: database == const $CopyWithPlaceholder()
          ? _value.database
          // ignore: cast_nullable_to_non_nullable
          : database as HealthReportDatabaseEnum,
      uptimeSeconds: uptimeSeconds == const $CopyWithPlaceholder()
          ? _value.uptimeSeconds
          // ignore: cast_nullable_to_non_nullable
          : uptimeSeconds as num,
    );
  }
}

extension $HealthReportCopyWith on HealthReport {
  /// Returns a callable class that can be used as follows: `instanceOfHealthReport.copyWith(...)` or like so:`instanceOfHealthReport.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$HealthReportCWProxy get copyWith => _$HealthReportCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HealthReport _$HealthReportFromJson(Map<String, dynamic> json) =>
    $checkedCreate('HealthReport', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['status', 'database', 'uptimeSeconds'],
      );
      final val = HealthReport(
        status: $checkedConvert(
          'status',
          (v) => $enumDecode(
            _$HealthReportStatusEnumEnumMap,
            v,
            unknownValue: HealthReportStatusEnum.unknownDefaultOpenApi,
          ),
        ),
        database: $checkedConvert(
          'database',
          (v) => $enumDecode(
            _$HealthReportDatabaseEnumEnumMap,
            v,
            unknownValue: HealthReportDatabaseEnum.unknownDefaultOpenApi,
          ),
        ),
        uptimeSeconds: $checkedConvert('uptimeSeconds', (v) => v as num),
      );
      return val;
    });

Map<String, dynamic> _$HealthReportToJson(HealthReport instance) =>
    <String, dynamic>{
      'status': _$HealthReportStatusEnumEnumMap[instance.status]!,
      'database': _$HealthReportDatabaseEnumEnumMap[instance.database]!,
      'uptimeSeconds': instance.uptimeSeconds,
    };

const _$HealthReportStatusEnumEnumMap = {
  HealthReportStatusEnum.ok: 'ok',
  HealthReportStatusEnum.degraded: 'degraded',
  HealthReportStatusEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};

const _$HealthReportDatabaseEnumEnumMap = {
  HealthReportDatabaseEnum.up: 'up',
  HealthReportDatabaseEnum.down: 'down',
  HealthReportDatabaseEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};
