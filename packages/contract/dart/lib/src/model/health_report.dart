//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'health_report.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class HealthReport {
  /// Returns a new [HealthReport] instance.
  HealthReport({

    required  this.status,

    required  this.database,

    required  this.uptimeSeconds,
  });

      /// `degraded` whenever any check below is down.
  @JsonKey(
    
    name: r'status',
    required: true,
    includeIfNull: false,
  unknownEnumValue: HealthReportStatusEnum.unknownDefaultOpenApi,
  )


  final HealthReportStatusEnum status;



  @JsonKey(
    
    name: r'database',
    required: true,
    includeIfNull: false,
  unknownEnumValue: HealthReportDatabaseEnum.unknownDefaultOpenApi,
  )


  final HealthReportDatabaseEnum database;



      /// Seconds since this process started, rounded.
  @JsonKey(
    
    name: r'uptimeSeconds',
    required: true,
    includeIfNull: false,
  )


  final num uptimeSeconds;





    @override
    bool operator ==(Object other) => identical(this, other) || other is HealthReport &&
      other.status == status &&
      other.database == database &&
      other.uptimeSeconds == uptimeSeconds;

    @override
    int get hashCode =>
        status.hashCode +
        database.hashCode +
        uptimeSeconds.hashCode;

  factory HealthReport.fromJson(Map<String, dynamic> json) => _$HealthReportFromJson(json);

  Map<String, dynamic> toJson() => _$HealthReportToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

/// `degraded` whenever any check below is down.
enum HealthReportStatusEnum {
@JsonValue(r'ok')
ok(r'ok'),
@JsonValue(r'degraded')
degraded(r'degraded'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const HealthReportStatusEnum(this.value);

final String value;

@override
String toString() => value;
}


enum HealthReportDatabaseEnum {
@JsonValue(r'up')
up(r'up'),
@JsonValue(r'down')
down(r'down'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const HealthReportDatabaseEnum(this.value);

final String value;

@override
String toString() => value;
}


