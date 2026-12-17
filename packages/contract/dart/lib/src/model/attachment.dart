//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'attachment.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class Attachment {
  /// Returns a new [Attachment] instance.
  Attachment({

    required  this.requestEventId,

    required  this.status,

    required  this.mime,

    required  this.confirmedAt,

    required  this.id,

    required  this.requestId,

    required  this.uploadedById,

    required  this.sizeBytes,

    required  this.createdAt,
  });

  @JsonKey(
    
    name: r'requestEventId',
    required: true,
    includeIfNull: true,
  )


  final String? requestEventId;



      /// `pending` until the upload is confirmed; only a confirmed file can be viewed.
  @JsonKey(
    
    name: r'status',
    required: true,
    includeIfNull: false,
  unknownEnumValue: AttachmentStatusEnum.unknownDefaultOpenApi,
  )


  final AttachmentStatusEnum status;



  @JsonKey(
    
    name: r'mime',
    required: true,
    includeIfNull: false,
  unknownEnumValue: AttachmentMimeEnum.unknownDefaultOpenApi,
  )


  final AttachmentMimeEnum mime;



  @JsonKey(
    
    name: r'confirmedAt',
    required: true,
    includeIfNull: true,
  )


  final DateTime? confirmedAt;



  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'requestId',
    required: true,
    includeIfNull: false,
  )


  final String requestId;



  @JsonKey(
    
    name: r'uploadedById',
    required: true,
    includeIfNull: false,
  )


  final String uploadedById;



  @JsonKey(
    
    name: r'sizeBytes',
    required: true,
    includeIfNull: false,
  )


  final num sizeBytes;



  @JsonKey(
    
    name: r'createdAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime createdAt;





    @override
    bool operator ==(Object other) => identical(this, other) || other is Attachment &&
      other.requestEventId == requestEventId &&
      other.status == status &&
      other.mime == mime &&
      other.confirmedAt == confirmedAt &&
      other.id == id &&
      other.requestId == requestId &&
      other.uploadedById == uploadedById &&
      other.sizeBytes == sizeBytes &&
      other.createdAt == createdAt;

    @override
    int get hashCode =>
        (requestEventId == null ? 0 : requestEventId.hashCode) +
        status.hashCode +
        mime.hashCode +
        (confirmedAt == null ? 0 : confirmedAt.hashCode) +
        id.hashCode +
        requestId.hashCode +
        uploadedById.hashCode +
        sizeBytes.hashCode +
        createdAt.hashCode;

  factory Attachment.fromJson(Map<String, dynamic> json) => _$AttachmentFromJson(json);

  Map<String, dynamic> toJson() => _$AttachmentToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

/// `pending` until the upload is confirmed; only a confirmed file can be viewed.
enum AttachmentStatusEnum {
@JsonValue(r'pending')
pending(r'pending'),
@JsonValue(r'confirmed')
confirmed(r'confirmed'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const AttachmentStatusEnum(this.value);

final String value;

@override
String toString() => value;
}


enum AttachmentMimeEnum {
@JsonValue(r'image/jpeg')
imageSlashJpeg(r'image/jpeg'),
@JsonValue(r'image/png')
imageSlashPng(r'image/png'),
@JsonValue(r'image/webp')
imageSlashWebp(r'image/webp'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const AttachmentMimeEnum(this.value);

final String value;

@override
String toString() => value;
}


