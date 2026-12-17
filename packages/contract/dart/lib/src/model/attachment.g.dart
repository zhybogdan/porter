// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'attachment.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AttachmentCWProxy {
  Attachment requestEventId(String? requestEventId);

  Attachment status(AttachmentStatusEnum status);

  Attachment mime(AttachmentMimeEnum mime);

  Attachment confirmedAt(DateTime? confirmedAt);

  Attachment id(String id);

  Attachment requestId(String requestId);

  Attachment uploadedById(String uploadedById);

  Attachment sizeBytes(num sizeBytes);

  Attachment createdAt(DateTime createdAt);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Attachment(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Attachment(...).copyWith(id: 12, name: "My name")
  /// ````
  Attachment call({
    String? requestEventId,
    AttachmentStatusEnum status,
    AttachmentMimeEnum mime,
    DateTime? confirmedAt,
    String id,
    String requestId,
    String uploadedById,
    num sizeBytes,
    DateTime createdAt,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfAttachment.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfAttachment.copyWith.fieldName(...)`
class _$AttachmentCWProxyImpl implements _$AttachmentCWProxy {
  const _$AttachmentCWProxyImpl(this._value);

  final Attachment _value;

  @override
  Attachment requestEventId(String? requestEventId) =>
      this(requestEventId: requestEventId);

  @override
  Attachment status(AttachmentStatusEnum status) => this(status: status);

  @override
  Attachment mime(AttachmentMimeEnum mime) => this(mime: mime);

  @override
  Attachment confirmedAt(DateTime? confirmedAt) =>
      this(confirmedAt: confirmedAt);

  @override
  Attachment id(String id) => this(id: id);

  @override
  Attachment requestId(String requestId) => this(requestId: requestId);

  @override
  Attachment uploadedById(String uploadedById) =>
      this(uploadedById: uploadedById);

  @override
  Attachment sizeBytes(num sizeBytes) => this(sizeBytes: sizeBytes);

  @override
  Attachment createdAt(DateTime createdAt) => this(createdAt: createdAt);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Attachment(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Attachment(...).copyWith(id: 12, name: "My name")
  /// ````
  Attachment call({
    Object? requestEventId = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
    Object? mime = const $CopyWithPlaceholder(),
    Object? confirmedAt = const $CopyWithPlaceholder(),
    Object? id = const $CopyWithPlaceholder(),
    Object? requestId = const $CopyWithPlaceholder(),
    Object? uploadedById = const $CopyWithPlaceholder(),
    Object? sizeBytes = const $CopyWithPlaceholder(),
    Object? createdAt = const $CopyWithPlaceholder(),
  }) {
    return Attachment(
      requestEventId: requestEventId == const $CopyWithPlaceholder()
          ? _value.requestEventId
          // ignore: cast_nullable_to_non_nullable
          : requestEventId as String?,
      status: status == const $CopyWithPlaceholder()
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as AttachmentStatusEnum,
      mime: mime == const $CopyWithPlaceholder()
          ? _value.mime
          // ignore: cast_nullable_to_non_nullable
          : mime as AttachmentMimeEnum,
      confirmedAt: confirmedAt == const $CopyWithPlaceholder()
          ? _value.confirmedAt
          // ignore: cast_nullable_to_non_nullable
          : confirmedAt as DateTime?,
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      requestId: requestId == const $CopyWithPlaceholder()
          ? _value.requestId
          // ignore: cast_nullable_to_non_nullable
          : requestId as String,
      uploadedById: uploadedById == const $CopyWithPlaceholder()
          ? _value.uploadedById
          // ignore: cast_nullable_to_non_nullable
          : uploadedById as String,
      sizeBytes: sizeBytes == const $CopyWithPlaceholder()
          ? _value.sizeBytes
          // ignore: cast_nullable_to_non_nullable
          : sizeBytes as num,
      createdAt: createdAt == const $CopyWithPlaceholder()
          ? _value.createdAt
          // ignore: cast_nullable_to_non_nullable
          : createdAt as DateTime,
    );
  }
}

extension $AttachmentCopyWith on Attachment {
  /// Returns a callable class that can be used as follows: `instanceOfAttachment.copyWith(...)` or like so:`instanceOfAttachment.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AttachmentCWProxy get copyWith => _$AttachmentCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Attachment _$AttachmentFromJson(Map<String, dynamic> json) =>
    $checkedCreate('Attachment', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'requestEventId',
          'status',
          'mime',
          'confirmedAt',
          'id',
          'requestId',
          'uploadedById',
          'sizeBytes',
          'createdAt',
        ],
      );
      final val = Attachment(
        requestEventId: $checkedConvert('requestEventId', (v) => v as String?),
        status: $checkedConvert(
          'status',
          (v) => $enumDecode(
            _$AttachmentStatusEnumEnumMap,
            v,
            unknownValue: AttachmentStatusEnum.unknownDefaultOpenApi,
          ),
        ),
        mime: $checkedConvert(
          'mime',
          (v) => $enumDecode(
            _$AttachmentMimeEnumEnumMap,
            v,
            unknownValue: AttachmentMimeEnum.unknownDefaultOpenApi,
          ),
        ),
        confirmedAt: $checkedConvert(
          'confirmedAt',
          (v) => v == null ? null : DateTime.parse(v as String),
        ),
        id: $checkedConvert('id', (v) => v as String),
        requestId: $checkedConvert('requestId', (v) => v as String),
        uploadedById: $checkedConvert('uploadedById', (v) => v as String),
        sizeBytes: $checkedConvert('sizeBytes', (v) => v as num),
        createdAt: $checkedConvert(
          'createdAt',
          (v) => DateTime.parse(v as String),
        ),
      );
      return val;
    });

Map<String, dynamic> _$AttachmentToJson(Attachment instance) =>
    <String, dynamic>{
      'requestEventId': instance.requestEventId,
      'status': _$AttachmentStatusEnumEnumMap[instance.status]!,
      'mime': _$AttachmentMimeEnumEnumMap[instance.mime]!,
      'confirmedAt': instance.confirmedAt?.toIso8601String(),
      'id': instance.id,
      'requestId': instance.requestId,
      'uploadedById': instance.uploadedById,
      'sizeBytes': instance.sizeBytes,
      'createdAt': instance.createdAt.toIso8601String(),
    };

const _$AttachmentStatusEnumEnumMap = {
  AttachmentStatusEnum.pending: 'pending',
  AttachmentStatusEnum.confirmed: 'confirmed',
  AttachmentStatusEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};

const _$AttachmentMimeEnumEnumMap = {
  AttachmentMimeEnum.imageSlashJpeg: 'image/jpeg',
  AttachmentMimeEnum.imageSlashPng: 'image/png',
  AttachmentMimeEnum.imageSlashWebp: 'image/webp',
  AttachmentMimeEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};
