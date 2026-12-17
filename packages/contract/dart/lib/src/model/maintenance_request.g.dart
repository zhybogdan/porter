// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'maintenance_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$MaintenanceRequestCWProxy {
  MaintenanceRequest unitId(String? unitId);

  MaintenanceRequest locationKind(
    MaintenanceRequestLocationKindEnum locationKind,
  );

  MaintenanceRequest category(MaintenanceRequestCategoryEnum category);

  MaintenanceRequest description(String? description);

  MaintenanceRequest status(MaintenanceRequestStatusEnum status);

  MaintenanceRequest priority(MaintenanceRequestPriorityEnum priority);

  MaintenanceRequest assignedToId(String? assignedToId);

  MaintenanceRequest dueAt(DateTime? dueAt);

  MaintenanceRequest closedAt(DateTime? closedAt);

  MaintenanceRequest events(List<MaintenanceRequestEvent> events);

  MaintenanceRequest attachments(List<Attachment> attachments);

  MaintenanceRequest id(String id);

  MaintenanceRequest propertyId(String propertyId);

  MaintenanceRequest title(String title);

  MaintenanceRequest createdById(String createdById);

  MaintenanceRequest clientRequestId(String clientRequestId);

  MaintenanceRequest createdAt(DateTime createdAt);

  MaintenanceRequest updatedAt(DateTime updatedAt);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `MaintenanceRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// MaintenanceRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  MaintenanceRequest call({
    String? unitId,
    MaintenanceRequestLocationKindEnum locationKind,
    MaintenanceRequestCategoryEnum category,
    String? description,
    MaintenanceRequestStatusEnum status,
    MaintenanceRequestPriorityEnum priority,
    String? assignedToId,
    DateTime? dueAt,
    DateTime? closedAt,
    List<MaintenanceRequestEvent> events,
    List<Attachment> attachments,
    String id,
    String propertyId,
    String title,
    String createdById,
    String clientRequestId,
    DateTime createdAt,
    DateTime updatedAt,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfMaintenanceRequest.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfMaintenanceRequest.copyWith.fieldName(...)`
class _$MaintenanceRequestCWProxyImpl implements _$MaintenanceRequestCWProxy {
  const _$MaintenanceRequestCWProxyImpl(this._value);

  final MaintenanceRequest _value;

  @override
  MaintenanceRequest unitId(String? unitId) => this(unitId: unitId);

  @override
  MaintenanceRequest locationKind(
    MaintenanceRequestLocationKindEnum locationKind,
  ) => this(locationKind: locationKind);

  @override
  MaintenanceRequest category(MaintenanceRequestCategoryEnum category) =>
      this(category: category);

  @override
  MaintenanceRequest description(String? description) =>
      this(description: description);

  @override
  MaintenanceRequest status(MaintenanceRequestStatusEnum status) =>
      this(status: status);

  @override
  MaintenanceRequest priority(MaintenanceRequestPriorityEnum priority) =>
      this(priority: priority);

  @override
  MaintenanceRequest assignedToId(String? assignedToId) =>
      this(assignedToId: assignedToId);

  @override
  MaintenanceRequest dueAt(DateTime? dueAt) => this(dueAt: dueAt);

  @override
  MaintenanceRequest closedAt(DateTime? closedAt) => this(closedAt: closedAt);

  @override
  MaintenanceRequest events(List<MaintenanceRequestEvent> events) =>
      this(events: events);

  @override
  MaintenanceRequest attachments(List<Attachment> attachments) =>
      this(attachments: attachments);

  @override
  MaintenanceRequest id(String id) => this(id: id);

  @override
  MaintenanceRequest propertyId(String propertyId) =>
      this(propertyId: propertyId);

  @override
  MaintenanceRequest title(String title) => this(title: title);

  @override
  MaintenanceRequest createdById(String createdById) =>
      this(createdById: createdById);

  @override
  MaintenanceRequest clientRequestId(String clientRequestId) =>
      this(clientRequestId: clientRequestId);

  @override
  MaintenanceRequest createdAt(DateTime createdAt) =>
      this(createdAt: createdAt);

  @override
  MaintenanceRequest updatedAt(DateTime updatedAt) =>
      this(updatedAt: updatedAt);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `MaintenanceRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// MaintenanceRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  MaintenanceRequest call({
    Object? unitId = const $CopyWithPlaceholder(),
    Object? locationKind = const $CopyWithPlaceholder(),
    Object? category = const $CopyWithPlaceholder(),
    Object? description = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
    Object? priority = const $CopyWithPlaceholder(),
    Object? assignedToId = const $CopyWithPlaceholder(),
    Object? dueAt = const $CopyWithPlaceholder(),
    Object? closedAt = const $CopyWithPlaceholder(),
    Object? events = const $CopyWithPlaceholder(),
    Object? attachments = const $CopyWithPlaceholder(),
    Object? id = const $CopyWithPlaceholder(),
    Object? propertyId = const $CopyWithPlaceholder(),
    Object? title = const $CopyWithPlaceholder(),
    Object? createdById = const $CopyWithPlaceholder(),
    Object? clientRequestId = const $CopyWithPlaceholder(),
    Object? createdAt = const $CopyWithPlaceholder(),
    Object? updatedAt = const $CopyWithPlaceholder(),
  }) {
    return MaintenanceRequest(
      unitId: unitId == const $CopyWithPlaceholder()
          ? _value.unitId
          // ignore: cast_nullable_to_non_nullable
          : unitId as String?,
      locationKind: locationKind == const $CopyWithPlaceholder()
          ? _value.locationKind
          // ignore: cast_nullable_to_non_nullable
          : locationKind as MaintenanceRequestLocationKindEnum,
      category: category == const $CopyWithPlaceholder()
          ? _value.category
          // ignore: cast_nullable_to_non_nullable
          : category as MaintenanceRequestCategoryEnum,
      description: description == const $CopyWithPlaceholder()
          ? _value.description
          // ignore: cast_nullable_to_non_nullable
          : description as String?,
      status: status == const $CopyWithPlaceholder()
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as MaintenanceRequestStatusEnum,
      priority: priority == const $CopyWithPlaceholder()
          ? _value.priority
          // ignore: cast_nullable_to_non_nullable
          : priority as MaintenanceRequestPriorityEnum,
      assignedToId: assignedToId == const $CopyWithPlaceholder()
          ? _value.assignedToId
          // ignore: cast_nullable_to_non_nullable
          : assignedToId as String?,
      dueAt: dueAt == const $CopyWithPlaceholder()
          ? _value.dueAt
          // ignore: cast_nullable_to_non_nullable
          : dueAt as DateTime?,
      closedAt: closedAt == const $CopyWithPlaceholder()
          ? _value.closedAt
          // ignore: cast_nullable_to_non_nullable
          : closedAt as DateTime?,
      events: events == const $CopyWithPlaceholder()
          ? _value.events
          // ignore: cast_nullable_to_non_nullable
          : events as List<MaintenanceRequestEvent>,
      attachments: attachments == const $CopyWithPlaceholder()
          ? _value.attachments
          // ignore: cast_nullable_to_non_nullable
          : attachments as List<Attachment>,
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      propertyId: propertyId == const $CopyWithPlaceholder()
          ? _value.propertyId
          // ignore: cast_nullable_to_non_nullable
          : propertyId as String,
      title: title == const $CopyWithPlaceholder()
          ? _value.title
          // ignore: cast_nullable_to_non_nullable
          : title as String,
      createdById: createdById == const $CopyWithPlaceholder()
          ? _value.createdById
          // ignore: cast_nullable_to_non_nullable
          : createdById as String,
      clientRequestId: clientRequestId == const $CopyWithPlaceholder()
          ? _value.clientRequestId
          // ignore: cast_nullable_to_non_nullable
          : clientRequestId as String,
      createdAt: createdAt == const $CopyWithPlaceholder()
          ? _value.createdAt
          // ignore: cast_nullable_to_non_nullable
          : createdAt as DateTime,
      updatedAt: updatedAt == const $CopyWithPlaceholder()
          ? _value.updatedAt
          // ignore: cast_nullable_to_non_nullable
          : updatedAt as DateTime,
    );
  }
}

extension $MaintenanceRequestCopyWith on MaintenanceRequest {
  /// Returns a callable class that can be used as follows: `instanceOfMaintenanceRequest.copyWith(...)` or like so:`instanceOfMaintenanceRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$MaintenanceRequestCWProxy get copyWith =>
      _$MaintenanceRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MaintenanceRequest _$MaintenanceRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('MaintenanceRequest', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'unitId',
      'locationKind',
      'category',
      'description',
      'status',
      'priority',
      'assignedToId',
      'dueAt',
      'closedAt',
      'events',
      'attachments',
      'id',
      'propertyId',
      'title',
      'createdById',
      'clientRequestId',
      'createdAt',
      'updatedAt',
    ],
  );
  final val = MaintenanceRequest(
    unitId: $checkedConvert('unitId', (v) => v as String?),
    locationKind: $checkedConvert(
      'locationKind',
      (v) => $enumDecode(
        _$MaintenanceRequestLocationKindEnumEnumMap,
        v,
        unknownValue: MaintenanceRequestLocationKindEnum.unknownDefaultOpenApi,
      ),
    ),
    category: $checkedConvert(
      'category',
      (v) => $enumDecode(
        _$MaintenanceRequestCategoryEnumEnumMap,
        v,
        unknownValue: MaintenanceRequestCategoryEnum.unknownDefaultOpenApi,
      ),
    ),
    description: $checkedConvert('description', (v) => v as String?),
    status: $checkedConvert(
      'status',
      (v) => $enumDecode(
        _$MaintenanceRequestStatusEnumEnumMap,
        v,
        unknownValue: MaintenanceRequestStatusEnum.unknownDefaultOpenApi,
      ),
    ),
    priority: $checkedConvert(
      'priority',
      (v) => $enumDecode(
        _$MaintenanceRequestPriorityEnumEnumMap,
        v,
        unknownValue: MaintenanceRequestPriorityEnum.unknownDefaultOpenApi,
      ),
    ),
    assignedToId: $checkedConvert('assignedToId', (v) => v as String?),
    dueAt: $checkedConvert(
      'dueAt',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
    closedAt: $checkedConvert(
      'closedAt',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
    events: $checkedConvert(
      'events',
      (v) => (v as List<dynamic>)
          .map(
            (e) => MaintenanceRequestEvent.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
    ),
    attachments: $checkedConvert(
      'attachments',
      (v) => (v as List<dynamic>)
          .map((e) => Attachment.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
    id: $checkedConvert('id', (v) => v as String),
    propertyId: $checkedConvert('propertyId', (v) => v as String),
    title: $checkedConvert('title', (v) => v as String),
    createdById: $checkedConvert('createdById', (v) => v as String),
    clientRequestId: $checkedConvert('clientRequestId', (v) => v as String),
    createdAt: $checkedConvert('createdAt', (v) => DateTime.parse(v as String)),
    updatedAt: $checkedConvert('updatedAt', (v) => DateTime.parse(v as String)),
  );
  return val;
});

Map<String, dynamic> _$MaintenanceRequestToJson(MaintenanceRequest instance) =>
    <String, dynamic>{
      'unitId': instance.unitId,
      'locationKind':
          _$MaintenanceRequestLocationKindEnumEnumMap[instance.locationKind]!,
      'category': _$MaintenanceRequestCategoryEnumEnumMap[instance.category]!,
      'description': instance.description,
      'status': _$MaintenanceRequestStatusEnumEnumMap[instance.status]!,
      'priority': _$MaintenanceRequestPriorityEnumEnumMap[instance.priority]!,
      'assignedToId': instance.assignedToId,
      'dueAt': instance.dueAt?.toIso8601String(),
      'closedAt': instance.closedAt?.toIso8601String(),
      'events': instance.events.map((e) => e.toJson()).toList(),
      'attachments': instance.attachments.map((e) => e.toJson()).toList(),
      'id': instance.id,
      'propertyId': instance.propertyId,
      'title': instance.title,
      'createdById': instance.createdById,
      'clientRequestId': instance.clientRequestId,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
    };

const _$MaintenanceRequestLocationKindEnumEnumMap = {
  MaintenanceRequestLocationKindEnum.unit: 'unit',
  MaintenanceRequestLocationKindEnum.commonArea: 'common_area',
  MaintenanceRequestLocationKindEnum.parking: 'parking',
  MaintenanceRequestLocationKindEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};

const _$MaintenanceRequestCategoryEnumEnumMap = {
  MaintenanceRequestCategoryEnum.plumbing: 'plumbing',
  MaintenanceRequestCategoryEnum.electrical: 'electrical',
  MaintenanceRequestCategoryEnum.heating: 'heating',
  MaintenanceRequestCategoryEnum.appliances: 'appliances',
  MaintenanceRequestCategoryEnum.commonAreas: 'common_areas',
  MaintenanceRequestCategoryEnum.other: 'other',
  MaintenanceRequestCategoryEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};

const _$MaintenanceRequestStatusEnumEnumMap = {
  MaintenanceRequestStatusEnum.open: 'open',
  MaintenanceRequestStatusEnum.assigned: 'assigned',
  MaintenanceRequestStatusEnum.inProgress: 'in_progress',
  MaintenanceRequestStatusEnum.done: 'done',
  MaintenanceRequestStatusEnum.cancelled: 'cancelled',
  MaintenanceRequestStatusEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};

const _$MaintenanceRequestPriorityEnumEnumMap = {
  MaintenanceRequestPriorityEnum.low: 'low',
  MaintenanceRequestPriorityEnum.normal: 'normal',
  MaintenanceRequestPriorityEnum.high: 'high',
  MaintenanceRequestPriorityEnum.urgent: 'urgent',
  MaintenanceRequestPriorityEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
