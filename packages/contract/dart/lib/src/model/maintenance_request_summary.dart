//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'maintenance_request_summary.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class MaintenanceRequestSummary {
  /// Returns a new [MaintenanceRequestSummary] instance.
  MaintenanceRequestSummary({

    required  this.unitId,

    required  this.locationKind,

    required  this.category,

    required  this.description,

    required  this.status,

    required  this.priority,

    required  this.assignedToId,

    required  this.dueAt,

    required  this.closedAt,

    required  this.id,

    required  this.propertyId,

    required  this.title,

    required  this.createdById,

    required  this.clientRequestId,

    required  this.createdAt,

    required  this.updatedAt,
  });

  @JsonKey(
    
    name: r'unitId',
    required: true,
    includeIfNull: true,
  )


  final String? unitId;



  @JsonKey(
    
    name: r'locationKind',
    required: true,
    includeIfNull: false,
  unknownEnumValue: MaintenanceRequestSummaryLocationKindEnum.unknownDefaultOpenApi,
  )


  final MaintenanceRequestSummaryLocationKindEnum locationKind;



  @JsonKey(
    
    name: r'category',
    required: true,
    includeIfNull: false,
  unknownEnumValue: MaintenanceRequestSummaryCategoryEnum.unknownDefaultOpenApi,
  )


  final MaintenanceRequestSummaryCategoryEnum category;



  @JsonKey(
    
    name: r'description',
    required: true,
    includeIfNull: true,
  )


  final String? description;



      /// A copy of where the events have taken it; `events` is the history.
  @JsonKey(
    
    name: r'status',
    required: true,
    includeIfNull: false,
  unknownEnumValue: MaintenanceRequestSummaryStatusEnum.unknownDefaultOpenApi,
  )


  final MaintenanceRequestSummaryStatusEnum status;



  @JsonKey(
    
    name: r'priority',
    required: true,
    includeIfNull: false,
  unknownEnumValue: MaintenanceRequestSummaryPriorityEnum.unknownDefaultOpenApi,
  )


  final MaintenanceRequestSummaryPriorityEnum priority;



  @JsonKey(
    
    name: r'assignedToId',
    required: true,
    includeIfNull: true,
  )


  final String? assignedToId;



  @JsonKey(
    
    name: r'dueAt',
    required: true,
    includeIfNull: true,
  )


  final DateTime? dueAt;



      /// Set while the request is `done` or `cancelled`.
  @JsonKey(
    
    name: r'closedAt',
    required: true,
    includeIfNull: true,
  )


  final DateTime? closedAt;



  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'propertyId',
    required: true,
    includeIfNull: false,
  )


  final String propertyId;



  @JsonKey(
    
    name: r'title',
    required: true,
    includeIfNull: false,
  )


  final String title;



  @JsonKey(
    
    name: r'createdById',
    required: true,
    includeIfNull: false,
  )


  final String createdById;



      /// The key the client sent, so it can match the answer to its queue.
  @JsonKey(
    
    name: r'clientRequestId',
    required: true,
    includeIfNull: false,
  )


  final String clientRequestId;



  @JsonKey(
    
    name: r'createdAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime createdAt;



      /// For display. To change the request, send the `ETag` as `If-Match`.
  @JsonKey(
    
    name: r'updatedAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime updatedAt;





    @override
    bool operator ==(Object other) => identical(this, other) || other is MaintenanceRequestSummary &&
      other.unitId == unitId &&
      other.locationKind == locationKind &&
      other.category == category &&
      other.description == description &&
      other.status == status &&
      other.priority == priority &&
      other.assignedToId == assignedToId &&
      other.dueAt == dueAt &&
      other.closedAt == closedAt &&
      other.id == id &&
      other.propertyId == propertyId &&
      other.title == title &&
      other.createdById == createdById &&
      other.clientRequestId == clientRequestId &&
      other.createdAt == createdAt &&
      other.updatedAt == updatedAt;

    @override
    int get hashCode =>
        (unitId == null ? 0 : unitId.hashCode) +
        locationKind.hashCode +
        category.hashCode +
        (description == null ? 0 : description.hashCode) +
        status.hashCode +
        priority.hashCode +
        (assignedToId == null ? 0 : assignedToId.hashCode) +
        (dueAt == null ? 0 : dueAt.hashCode) +
        (closedAt == null ? 0 : closedAt.hashCode) +
        id.hashCode +
        propertyId.hashCode +
        title.hashCode +
        createdById.hashCode +
        clientRequestId.hashCode +
        createdAt.hashCode +
        updatedAt.hashCode;

  factory MaintenanceRequestSummary.fromJson(Map<String, dynamic> json) => _$MaintenanceRequestSummaryFromJson(json);

  Map<String, dynamic> toJson() => _$MaintenanceRequestSummaryToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum MaintenanceRequestSummaryLocationKindEnum {
@JsonValue(r'unit')
unit(r'unit'),
@JsonValue(r'common_area')
commonArea(r'common_area'),
@JsonValue(r'parking')
parking(r'parking'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const MaintenanceRequestSummaryLocationKindEnum(this.value);

final String value;

@override
String toString() => value;
}


enum MaintenanceRequestSummaryCategoryEnum {
@JsonValue(r'plumbing')
plumbing(r'plumbing'),
@JsonValue(r'electrical')
electrical(r'electrical'),
@JsonValue(r'heating')
heating(r'heating'),
@JsonValue(r'appliances')
appliances(r'appliances'),
@JsonValue(r'common_areas')
commonAreas(r'common_areas'),
@JsonValue(r'other')
other(r'other'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const MaintenanceRequestSummaryCategoryEnum(this.value);

final String value;

@override
String toString() => value;
}


/// A copy of where the events have taken it; `events` is the history.
enum MaintenanceRequestSummaryStatusEnum {
@JsonValue(r'open')
open(r'open'),
@JsonValue(r'assigned')
assigned(r'assigned'),
@JsonValue(r'in_progress')
inProgress(r'in_progress'),
@JsonValue(r'done')
done(r'done'),
@JsonValue(r'cancelled')
cancelled(r'cancelled'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const MaintenanceRequestSummaryStatusEnum(this.value);

final String value;

@override
String toString() => value;
}


enum MaintenanceRequestSummaryPriorityEnum {
@JsonValue(r'low')
low(r'low'),
@JsonValue(r'normal')
normal(r'normal'),
@JsonValue(r'high')
high(r'high'),
@JsonValue(r'urgent')
urgent(r'urgent'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const MaintenanceRequestSummaryPriorityEnum(this.value);

final String value;

@override
String toString() => value;
}


