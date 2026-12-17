// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'presign_attachment_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PresignAttachmentDtoCWProxy {
  PresignAttachmentDto mime(PresignAttachmentDtoMimeEnum mime);

  PresignAttachmentDto sizeBytes(num sizeBytes);

  PresignAttachmentDto requestId(String requestId);

  PresignAttachmentDto requestEventId(String? requestEventId);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `PresignAttachmentDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// PresignAttachmentDto(...).copyWith(id: 12, name: "My name")
  /// ````
  PresignAttachmentDto call({
    PresignAttachmentDtoMimeEnum mime,
    num sizeBytes,
    String requestId,
    String? requestEventId,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfPresignAttachmentDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfPresignAttachmentDto.copyWith.fieldName(...)`
class _$PresignAttachmentDtoCWProxyImpl
    implements _$PresignAttachmentDtoCWProxy {
  const _$PresignAttachmentDtoCWProxyImpl(this._value);

  final PresignAttachmentDto _value;

  @override
  PresignAttachmentDto mime(PresignAttachmentDtoMimeEnum mime) =>
      this(mime: mime);

  @override
  PresignAttachmentDto sizeBytes(num sizeBytes) => this(sizeBytes: sizeBytes);

  @override
  PresignAttachmentDto requestId(String requestId) =>
      this(requestId: requestId);

  @override
  PresignAttachmentDto requestEventId(String? requestEventId) =>
      this(requestEventId: requestEventId);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `PresignAttachmentDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// PresignAttachmentDto(...).copyWith(id: 12, name: "My name")
  /// ````
  PresignAttachmentDto call({
    Object? mime = const $CopyWithPlaceholder(),
    Object? sizeBytes = const $CopyWithPlaceholder(),
    Object? requestId = const $CopyWithPlaceholder(),
    Object? requestEventId = const $CopyWithPlaceholder(),
  }) {
    return PresignAttachmentDto(
      mime: mime == const $CopyWithPlaceholder()
          ? _value.mime
          // ignore: cast_nullable_to_non_nullable
          : mime as PresignAttachmentDtoMimeEnum,
      sizeBytes: sizeBytes == const $CopyWithPlaceholder()
          ? _value.sizeBytes
          // ignore: cast_nullable_to_non_nullable
          : sizeBytes as num,
      requestId: requestId == const $CopyWithPlaceholder()
          ? _value.requestId
          // ignore: cast_nullable_to_non_nullable
          : requestId as String,
      requestEventId: requestEventId == const $CopyWithPlaceholder()
          ? _value.requestEventId
          // ignore: cast_nullable_to_non_nullable
          : requestEventId as String?,
    );
  }
}

extension $PresignAttachmentDtoCopyWith on PresignAttachmentDto {
  /// Returns a callable class that can be used as follows: `instanceOfPresignAttachmentDto.copyWith(...)` or like so:`instanceOfPresignAttachmentDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PresignAttachmentDtoCWProxy get copyWith =>
      _$PresignAttachmentDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PresignAttachmentDto _$PresignAttachmentDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('PresignAttachmentDto', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['mime', 'sizeBytes', 'requestId']);
  final val = PresignAttachmentDto(
    mime: $checkedConvert(
      'mime',
      (v) => $enumDecode(
        _$PresignAttachmentDtoMimeEnumEnumMap,
        v,
        unknownValue: PresignAttachmentDtoMimeEnum.unknownDefaultOpenApi,
      ),
    ),
    sizeBytes: $checkedConvert('sizeBytes', (v) => v as num),
    requestId: $checkedConvert('requestId', (v) => v as String),
    requestEventId: $checkedConvert('requestEventId', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$PresignAttachmentDtoToJson(
  PresignAttachmentDto instance,
) => <String, dynamic>{
  'mime': _$PresignAttachmentDtoMimeEnumEnumMap[instance.mime]!,
  'sizeBytes': instance.sizeBytes,
  'requestId': instance.requestId,
  'requestEventId': ?instance.requestEventId,
};

const _$PresignAttachmentDtoMimeEnumEnumMap = {
  PresignAttachmentDtoMimeEnum.imageSlashJpeg: 'image/jpeg',
  PresignAttachmentDtoMimeEnum.imageSlashPng: 'image/png',
  PresignAttachmentDtoMimeEnum.imageSlashWebp: 'image/webp',
  PresignAttachmentDtoMimeEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
