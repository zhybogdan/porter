// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'maintenance_request_event.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$MaintenanceRequestEventCWProxy {
  MaintenanceRequestEvent type(MaintenanceRequestEventTypeEnum type);

  MaintenanceRequestEvent fromStatus(
    MaintenanceRequestEventFromStatusEnum? fromStatus,
  );

  MaintenanceRequestEvent toStatus(
    MaintenanceRequestEventToStatusEnum? toStatus,
  );

  MaintenanceRequestEvent assigneeId(String? assigneeId);

  MaintenanceRequestEvent note(String? note);

  MaintenanceRequestEvent id(String id);

  MaintenanceRequestEvent actorId(String actorId);

  MaintenanceRequestEvent actor(RequestEventActor actor);

  MaintenanceRequestEvent occurredAt(DateTime occurredAt);

  MaintenanceRequestEvent receivedAt(DateTime receivedAt);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `MaintenanceRequestEvent(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// MaintenanceRequestEvent(...).copyWith(id: 12, name: "My name")
  /// ````
  MaintenanceRequestEvent call({
    MaintenanceRequestEventTypeEnum type,
    MaintenanceRequestEventFromStatusEnum? fromStatus,
    MaintenanceRequestEventToStatusEnum? toStatus,
    String? assigneeId,
    String? note,
    String id,
    String actorId,
    RequestEventActor actor,
    DateTime occurredAt,
    DateTime receivedAt,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfMaintenanceRequestEvent.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfMaintenanceRequestEvent.copyWith.fieldName(...)`
class _$MaintenanceRequestEventCWProxyImpl
    implements _$MaintenanceRequestEventCWProxy {
  const _$MaintenanceRequestEventCWProxyImpl(this._value);

  final MaintenanceRequestEvent _value;

  @override
  MaintenanceRequestEvent type(MaintenanceRequestEventTypeEnum type) =>
      this(type: type);

  @override
  MaintenanceRequestEvent fromStatus(
    MaintenanceRequestEventFromStatusEnum? fromStatus,
  ) => this(fromStatus: fromStatus);

  @override
  MaintenanceRequestEvent toStatus(
    MaintenanceRequestEventToStatusEnum? toStatus,
  ) => this(toStatus: toStatus);

  @override
  MaintenanceRequestEvent assigneeId(String? assigneeId) =>
      this(assigneeId: assigneeId);

  @override
  MaintenanceRequestEvent note(String? note) => this(note: note);

  @override
  MaintenanceRequestEvent id(String id) => this(id: id);

  @override
  MaintenanceRequestEvent actorId(String actorId) => this(actorId: actorId);

  @override
  MaintenanceRequestEvent actor(RequestEventActor actor) => this(actor: actor);

  @override
  MaintenanceRequestEvent occurredAt(DateTime occurredAt) =>
      this(occurredAt: occurredAt);

  @override
  MaintenanceRequestEvent receivedAt(DateTime receivedAt) =>
      this(receivedAt: receivedAt);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `MaintenanceRequestEvent(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// MaintenanceRequestEvent(...).copyWith(id: 12, name: "My name")
  /// ````
  MaintenanceRequestEvent call({
    Object? type = const $CopyWithPlaceholder(),
    Object? fromStatus = const $CopyWithPlaceholder(),
    Object? toStatus = const $CopyWithPlaceholder(),
    Object? assigneeId = const $CopyWithPlaceholder(),
    Object? note = const $CopyWithPlaceholder(),
    Object? id = const $CopyWithPlaceholder(),
    Object? actorId = const $CopyWithPlaceholder(),
    Object? actor = const $CopyWithPlaceholder(),
    Object? occurredAt = const $CopyWithPlaceholder(),
    Object? receivedAt = const $CopyWithPlaceholder(),
  }) {
    return MaintenanceRequestEvent(
      type: type == const $CopyWithPlaceholder()
          ? _value.type
          // ignore: cast_nullable_to_non_nullable
          : type as MaintenanceRequestEventTypeEnum,
      fromStatus: fromStatus == const $CopyWithPlaceholder()
          ? _value.fromStatus
          // ignore: cast_nullable_to_non_nullable
          : fromStatus as MaintenanceRequestEventFromStatusEnum?,
      toStatus: toStatus == const $CopyWithPlaceholder()
          ? _value.toStatus
          // ignore: cast_nullable_to_non_nullable
          : toStatus as MaintenanceRequestEventToStatusEnum?,
      assigneeId: assigneeId == const $CopyWithPlaceholder()
          ? _value.assigneeId
          // ignore: cast_nullable_to_non_nullable
          : assigneeId as String?,
      note: note == const $CopyWithPlaceholder()
          ? _value.note
          // ignore: cast_nullable_to_non_nullable
          : note as String?,
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      actorId: actorId == const $CopyWithPlaceholder()
          ? _value.actorId
          // ignore: cast_nullable_to_non_nullable
          : actorId as String,
      actor: actor == const $CopyWithPlaceholder()
          ? _value.actor
          // ignore: cast_nullable_to_non_nullable
          : actor as RequestEventActor,
      occurredAt: occurredAt == const $CopyWithPlaceholder()
          ? _value.occurredAt
          // ignore: cast_nullable_to_non_nullable
          : occurredAt as DateTime,
      receivedAt: receivedAt == const $CopyWithPlaceholder()
          ? _value.receivedAt
          // ignore: cast_nullable_to_non_nullable
          : receivedAt as DateTime,
    );
  }
}

extension $MaintenanceRequestEventCopyWith on MaintenanceRequestEvent {
  /// Returns a callable class that can be used as follows: `instanceOfMaintenanceRequestEvent.copyWith(...)` or like so:`instanceOfMaintenanceRequestEvent.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$MaintenanceRequestEventCWProxy get copyWith =>
      _$MaintenanceRequestEventCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MaintenanceRequestEvent _$MaintenanceRequestEventFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('MaintenanceRequestEvent', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'type',
      'fromStatus',
      'toStatus',
      'assigneeId',
      'note',
      'id',
      'actorId',
      'actor',
      'occurredAt',
      'receivedAt',
    ],
  );
  final val = MaintenanceRequestEvent(
    type: $checkedConvert(
      'type',
      (v) => $enumDecode(
        _$MaintenanceRequestEventTypeEnumEnumMap,
        v,
        unknownValue: MaintenanceRequestEventTypeEnum.unknownDefaultOpenApi,
      ),
    ),
    fromStatus: $checkedConvert(
      'fromStatus',
      (v) => $enumDecodeNullable(
        _$MaintenanceRequestEventFromStatusEnumEnumMap,
        v,
        unknownValue:
            MaintenanceRequestEventFromStatusEnum.unknownDefaultOpenApi,
      ),
    ),
    toStatus: $checkedConvert(
      'toStatus',
      (v) => $enumDecodeNullable(
        _$MaintenanceRequestEventToStatusEnumEnumMap,
        v,
        unknownValue: MaintenanceRequestEventToStatusEnum.unknownDefaultOpenApi,
      ),
    ),
    assigneeId: $checkedConvert('assigneeId', (v) => v as String?),
    note: $checkedConvert('note', (v) => v as String?),
    id: $checkedConvert('id', (v) => v as String),
    actorId: $checkedConvert('actorId', (v) => v as String),
    actor: $checkedConvert(
      'actor',
      (v) => RequestEventActor.fromJson(v as Map<String, dynamic>),
    ),
    occurredAt: $checkedConvert(
      'occurredAt',
      (v) => DateTime.parse(v as String),
    ),
    receivedAt: $checkedConvert(
      'receivedAt',
      (v) => DateTime.parse(v as String),
    ),
  );
  return val;
});

Map<String, dynamic> _$MaintenanceRequestEventToJson(
  MaintenanceRequestEvent instance,
) => <String, dynamic>{
  'type': _$MaintenanceRequestEventTypeEnumEnumMap[instance.type]!,
  'fromStatus':
      _$MaintenanceRequestEventFromStatusEnumEnumMap[instance.fromStatus],
  'toStatus': _$MaintenanceRequestEventToStatusEnumEnumMap[instance.toStatus],
  'assigneeId': instance.assigneeId,
  'note': instance.note,
  'id': instance.id,
  'actorId': instance.actorId,
  'actor': instance.actor.toJson(),
  'occurredAt': instance.occurredAt.toIso8601String(),
  'receivedAt': instance.receivedAt.toIso8601String(),
};

const _$MaintenanceRequestEventTypeEnumEnumMap = {
  MaintenanceRequestEventTypeEnum.created: 'created',
  MaintenanceRequestEventTypeEnum.statusChanged: 'status_changed',
  MaintenanceRequestEventTypeEnum.assigned: 'assigned',
  MaintenanceRequestEventTypeEnum.comment: 'comment',
  MaintenanceRequestEventTypeEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};

const _$MaintenanceRequestEventFromStatusEnumEnumMap = {
  MaintenanceRequestEventFromStatusEnum.open: 'open',
  MaintenanceRequestEventFromStatusEnum.assigned: 'assigned',
  MaintenanceRequestEventFromStatusEnum.inProgress: 'in_progress',
  MaintenanceRequestEventFromStatusEnum.done: 'done',
  MaintenanceRequestEventFromStatusEnum.cancelled: 'cancelled',
  MaintenanceRequestEventFromStatusEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};

const _$MaintenanceRequestEventToStatusEnumEnumMap = {
  MaintenanceRequestEventToStatusEnum.open: 'open',
  MaintenanceRequestEventToStatusEnum.assigned: 'assigned',
  MaintenanceRequestEventToStatusEnum.inProgress: 'in_progress',
  MaintenanceRequestEventToStatusEnum.done: 'done',
  MaintenanceRequestEventToStatusEnum.cancelled: 'cancelled',
  MaintenanceRequestEventToStatusEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
