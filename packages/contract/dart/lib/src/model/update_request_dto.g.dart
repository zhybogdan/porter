// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_request_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$UpdateRequestDtoCWProxy {
  UpdateRequestDto assignedToId(String? assignedToId);

  UpdateRequestDto priority(UpdateRequestDtoPriorityEnum? priority);

  UpdateRequestDto dueAt(DateTime? dueAt);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `UpdateRequestDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// UpdateRequestDto(...).copyWith(id: 12, name: "My name")
  /// ````
  UpdateRequestDto call({
    String? assignedToId,
    UpdateRequestDtoPriorityEnum? priority,
    DateTime? dueAt,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfUpdateRequestDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfUpdateRequestDto.copyWith.fieldName(...)`
class _$UpdateRequestDtoCWProxyImpl implements _$UpdateRequestDtoCWProxy {
  const _$UpdateRequestDtoCWProxyImpl(this._value);

  final UpdateRequestDto _value;

  @override
  UpdateRequestDto assignedToId(String? assignedToId) =>
      this(assignedToId: assignedToId);

  @override
  UpdateRequestDto priority(UpdateRequestDtoPriorityEnum? priority) =>
      this(priority: priority);

  @override
  UpdateRequestDto dueAt(DateTime? dueAt) => this(dueAt: dueAt);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `UpdateRequestDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// UpdateRequestDto(...).copyWith(id: 12, name: "My name")
  /// ````
  UpdateRequestDto call({
    Object? assignedToId = const $CopyWithPlaceholder(),
    Object? priority = const $CopyWithPlaceholder(),
    Object? dueAt = const $CopyWithPlaceholder(),
  }) {
    return UpdateRequestDto(
      assignedToId: assignedToId == const $CopyWithPlaceholder()
          ? _value.assignedToId
          // ignore: cast_nullable_to_non_nullable
          : assignedToId as String?,
      priority: priority == const $CopyWithPlaceholder()
          ? _value.priority
          // ignore: cast_nullable_to_non_nullable
          : priority as UpdateRequestDtoPriorityEnum?,
      dueAt: dueAt == const $CopyWithPlaceholder()
          ? _value.dueAt
          // ignore: cast_nullable_to_non_nullable
          : dueAt as DateTime?,
    );
  }
}

extension $UpdateRequestDtoCopyWith on UpdateRequestDto {
  /// Returns a callable class that can be used as follows: `instanceOfUpdateRequestDto.copyWith(...)` or like so:`instanceOfUpdateRequestDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$UpdateRequestDtoCWProxy get copyWith => _$UpdateRequestDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UpdateRequestDto _$UpdateRequestDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('UpdateRequestDto', json, ($checkedConvert) {
      final val = UpdateRequestDto(
        assignedToId: $checkedConvert('assignedToId', (v) => v as String?),
        priority: $checkedConvert(
          'priority',
          (v) => $enumDecodeNullable(
            _$UpdateRequestDtoPriorityEnumEnumMap,
            v,
            unknownValue: UpdateRequestDtoPriorityEnum.unknownDefaultOpenApi,
          ),
        ),
        dueAt: $checkedConvert(
          'dueAt',
          (v) => v == null ? null : DateTime.parse(v as String),
        ),
      );
      return val;
    });

Map<String, dynamic> _$UpdateRequestDtoToJson(UpdateRequestDto instance) =>
    <String, dynamic>{
      'assignedToId': ?instance.assignedToId,
      'priority': ?_$UpdateRequestDtoPriorityEnumEnumMap[instance.priority],
      'dueAt': ?instance.dueAt?.toIso8601String(),
    };

const _$UpdateRequestDtoPriorityEnumEnumMap = {
  UpdateRequestDtoPriorityEnum.low: 'low',
  UpdateRequestDtoPriorityEnum.normal: 'normal',
  UpdateRequestDtoPriorityEnum.high: 'high',
  UpdateRequestDtoPriorityEnum.urgent: 'urgent',
  UpdateRequestDtoPriorityEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
