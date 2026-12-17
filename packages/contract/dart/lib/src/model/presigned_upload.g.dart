// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'presigned_upload.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PresignedUploadCWProxy {
  PresignedUpload attachment(Attachment attachment);

  PresignedUpload upload(UploadInstructions upload);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `PresignedUpload(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// PresignedUpload(...).copyWith(id: 12, name: "My name")
  /// ````
  PresignedUpload call({Attachment attachment, UploadInstructions upload});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfPresignedUpload.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfPresignedUpload.copyWith.fieldName(...)`
class _$PresignedUploadCWProxyImpl implements _$PresignedUploadCWProxy {
  const _$PresignedUploadCWProxyImpl(this._value);

  final PresignedUpload _value;

  @override
  PresignedUpload attachment(Attachment attachment) =>
      this(attachment: attachment);

  @override
  PresignedUpload upload(UploadInstructions upload) => this(upload: upload);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `PresignedUpload(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// PresignedUpload(...).copyWith(id: 12, name: "My name")
  /// ````
  PresignedUpload call({
    Object? attachment = const $CopyWithPlaceholder(),
    Object? upload = const $CopyWithPlaceholder(),
  }) {
    return PresignedUpload(
      attachment: attachment == const $CopyWithPlaceholder()
          ? _value.attachment
          // ignore: cast_nullable_to_non_nullable
          : attachment as Attachment,
      upload: upload == const $CopyWithPlaceholder()
          ? _value.upload
          // ignore: cast_nullable_to_non_nullable
          : upload as UploadInstructions,
    );
  }
}

extension $PresignedUploadCopyWith on PresignedUpload {
  /// Returns a callable class that can be used as follows: `instanceOfPresignedUpload.copyWith(...)` or like so:`instanceOfPresignedUpload.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PresignedUploadCWProxy get copyWith => _$PresignedUploadCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PresignedUpload _$PresignedUploadFromJson(Map<String, dynamic> json) =>
    $checkedCreate('PresignedUpload', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['attachment', 'upload']);
      final val = PresignedUpload(
        attachment: $checkedConvert(
          'attachment',
          (v) => Attachment.fromJson(v as Map<String, dynamic>),
        ),
        upload: $checkedConvert(
          'upload',
          (v) => UploadInstructions.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    });

Map<String, dynamic> _$PresignedUploadToJson(PresignedUpload instance) =>
    <String, dynamic>{
      'attachment': instance.attachment.toJson(),
      'upload': instance.upload.toJson(),
    };
