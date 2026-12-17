//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:porter_api/src/model/request_event_actor.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'maintenance_request_event.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class MaintenanceRequestEvent {
  /// Returns a new [MaintenanceRequestEvent] instance.
  MaintenanceRequestEvent({

    required  this.type,

    required  this.fromStatus,

    required  this.toStatus,

    required  this.assigneeId,

    required  this.note,

    required  this.id,

    required  this.actorId,

    required  this.actor,

    required  this.occurredAt,

    required  this.receivedAt,
  });

  @JsonKey(
    
    name: r'type',
    required: true,
    includeIfNull: false,
  unknownEnumValue: MaintenanceRequestEventTypeEnum.unknownDefaultOpenApi,
  )


  final MaintenanceRequestEventTypeEnum type;



  @JsonKey(
    
    name: r'fromStatus',
    required: true,
    includeIfNull: true,
  unknownEnumValue: MaintenanceRequestEventFromStatusEnum.unknownDefaultOpenApi,
  )


  final MaintenanceRequestEventFromStatusEnum? fromStatus;



  @JsonKey(
    
    name: r'toStatus',
    required: true,
    includeIfNull: true,
  unknownEnumValue: MaintenanceRequestEventToStatusEnum.unknownDefaultOpenApi,
  )


  final MaintenanceRequestEventToStatusEnum? toStatus;



      /// On an `assigned` event: the technician put on, or `null` when the technician was taken off. Always `null` on other events.
  @JsonKey(
    
    name: r'assigneeId',
    required: true,
    includeIfNull: true,
  )


  final String? assigneeId;



  @JsonKey(
    
    name: r'note',
    required: true,
    includeIfNull: true,
  )


  final String? note;



  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'actorId',
    required: true,
    includeIfNull: false,
  )


  final String actorId;



  @JsonKey(
    
    name: r'actor',
    required: true,
    includeIfNull: false,
  )


  final RequestEventActor actor;



      /// When it happened where it happened: on the phone, if it was offline.
  @JsonKey(
    
    name: r'occurredAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime occurredAt;



      /// When the server got it.
  @JsonKey(
    
    name: r'receivedAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime receivedAt;





    @override
    bool operator ==(Object other) => identical(this, other) || other is MaintenanceRequestEvent &&
      other.type == type &&
      other.fromStatus == fromStatus &&
      other.toStatus == toStatus &&
      other.assigneeId == assigneeId &&
      other.note == note &&
      other.id == id &&
      other.actorId == actorId &&
      other.actor == actor &&
      other.occurredAt == occurredAt &&
      other.receivedAt == receivedAt;

    @override
    int get hashCode =>
        type.hashCode +
        (fromStatus == null ? 0 : fromStatus.hashCode) +
        (toStatus == null ? 0 : toStatus.hashCode) +
        (assigneeId == null ? 0 : assigneeId.hashCode) +
        (note == null ? 0 : note.hashCode) +
        id.hashCode +
        actorId.hashCode +
        actor.hashCode +
        occurredAt.hashCode +
        receivedAt.hashCode;

  factory MaintenanceRequestEvent.fromJson(Map<String, dynamic> json) => _$MaintenanceRequestEventFromJson(json);

  Map<String, dynamic> toJson() => _$MaintenanceRequestEventToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum MaintenanceRequestEventTypeEnum {
@JsonValue(r'created')
created(r'created'),
@JsonValue(r'status_changed')
statusChanged(r'status_changed'),
@JsonValue(r'assigned')
assigned(r'assigned'),
@JsonValue(r'comment')
comment(r'comment'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const MaintenanceRequestEventTypeEnum(this.value);

final String value;

@override
String toString() => value;
}


enum MaintenanceRequestEventFromStatusEnum {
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

const MaintenanceRequestEventFromStatusEnum(this.value);

final String value;

@override
String toString() => value;
}


enum MaintenanceRequestEventToStatusEnum {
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

const MaintenanceRequestEventToStatusEnum(this.value);

final String value;

@override
String toString() => value;
}


