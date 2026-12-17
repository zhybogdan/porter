// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_request_event_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CreateRequestEventDtoCWProxy {
  CreateRequestEventDto type(CreateRequestEventDtoTypeEnum type);

  CreateRequestEventDto toStatus(CreateRequestEventDtoToStatusEnum? toStatus);

  CreateRequestEventDto clientEventId(String clientEventId);

  CreateRequestEventDto note(String? note);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CreateRequestEventDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CreateRequestEventDto(...).copyWith(id: 12, name: "My name")
  /// ````
  CreateRequestEventDto call({
    CreateRequestEventDtoTypeEnum type,
    CreateRequestEventDtoToStatusEnum? toStatus,
    String clientEventId,
    String? note,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCreateRequestEventDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCreateRequestEventDto.copyWith.fieldName(...)`
class _$CreateRequestEventDtoCWProxyImpl
    implements _$CreateRequestEventDtoCWProxy {
  const _$CreateRequestEventDtoCWProxyImpl(this._value);

  final CreateRequestEventDto _value;

  @override
  CreateRequestEventDto type(CreateRequestEventDtoTypeEnum type) =>
      this(type: type);

  @override
  CreateRequestEventDto toStatus(CreateRequestEventDtoToStatusEnum? toStatus) =>
      this(toStatus: toStatus);

  @override
  CreateRequestEventDto clientEventId(String clientEventId) =>
      this(clientEventId: clientEventId);

  @override
  CreateRequestEventDto note(String? note) => this(note: note);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CreateRequestEventDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CreateRequestEventDto(...).copyWith(id: 12, name: "My name")
  /// ````
  CreateRequestEventDto call({
    Object? type = const $CopyWithPlaceholder(),
    Object? toStatus = const $CopyWithPlaceholder(),
    Object? clientEventId = const $CopyWithPlaceholder(),
    Object? note = const $CopyWithPlaceholder(),
  }) {
    return CreateRequestEventDto(
      type: type == const $CopyWithPlaceholder()
          ? _value.type
          // ignore: cast_nullable_to_non_nullable
          : type as CreateRequestEventDtoTypeEnum,
      toStatus: toStatus == const $CopyWithPlaceholder()
          ? _value.toStatus
          // ignore: cast_nullable_to_non_nullable
          : toStatus as CreateRequestEventDtoToStatusEnum?,
      clientEventId: clientEventId == const $CopyWithPlaceholder()
          ? _value.clientEventId
          // ignore: cast_nullable_to_non_nullable
          : clientEventId as String,
      note: note == const $CopyWithPlaceholder()
          ? _value.note
          // ignore: cast_nullable_to_non_nullable
          : note as String?,
    );
  }
}

extension $CreateRequestEventDtoCopyWith on CreateRequestEventDto {
  /// Returns a callable class that can be used as follows: `instanceOfCreateRequestEventDto.copyWith(...)` or like so:`instanceOfCreateRequestEventDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CreateRequestEventDtoCWProxy get copyWith =>
      _$CreateRequestEventDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CreateRequestEventDto _$CreateRequestEventDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CreateRequestEventDto', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['type', 'clientEventId']);
  final val = CreateRequestEventDto(
    type: $checkedConvert(
      'type',
      (v) => $enumDecode(
        _$CreateRequestEventDtoTypeEnumEnumMap,
        v,
        unknownValue: CreateRequestEventDtoTypeEnum.unknownDefaultOpenApi,
      ),
    ),
    toStatus: $checkedConvert(
      'toStatus',
      (v) => $enumDecodeNullable(
        _$CreateRequestEventDtoToStatusEnumEnumMap,
        v,
        unknownValue: CreateRequestEventDtoToStatusEnum.unknownDefaultOpenApi,
      ),
    ),
    clientEventId: $checkedConvert('clientEventId', (v) => v as String),
    note: $checkedConvert('note', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$CreateRequestEventDtoToJson(
  CreateRequestEventDto instance,
) => <String, dynamic>{
  'type': _$CreateRequestEventDtoTypeEnumEnumMap[instance.type]!,
  'toStatus': ?_$CreateRequestEventDtoToStatusEnumEnumMap[instance.toStatus],
  'clientEventId': instance.clientEventId,
  'note': ?instance.note,
};

const _$CreateRequestEventDtoTypeEnumEnumMap = {
  CreateRequestEventDtoTypeEnum.statusChanged: 'status_changed',
  CreateRequestEventDtoTypeEnum.comment: 'comment',
  CreateRequestEventDtoTypeEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};

const _$CreateRequestEventDtoToStatusEnumEnumMap = {
  CreateRequestEventDtoToStatusEnum.open: 'open',
  CreateRequestEventDtoToStatusEnum.assigned: 'assigned',
  CreateRequestEventDtoToStatusEnum.inProgress: 'in_progress',
  CreateRequestEventDtoToStatusEnum.done: 'done',
  CreateRequestEventDtoToStatusEnum.cancelled: 'cancelled',
  CreateRequestEventDtoToStatusEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
