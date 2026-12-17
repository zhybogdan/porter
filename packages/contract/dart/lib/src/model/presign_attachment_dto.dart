//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'presign_attachment_dto.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PresignAttachmentDto {
  /// Returns a new [PresignAttachmentDto] instance.
  PresignAttachmentDto({

    required  this.mime,

    required  this.sizeBytes,

    required  this.requestId,

     this.requestEventId,
  });

  @JsonKey(
    
    name: r'mime',
    required: true,
    includeIfNull: false,
  unknownEnumValue: PresignAttachmentDtoMimeEnum.unknownDefaultOpenApi,
  )


  final PresignAttachmentDtoMimeEnum mime;



      /// The file's exact size in bytes.
          // minimum: 1
          // maximum: 10485760
  @JsonKey(
    
    name: r'sizeBytes',
    required: true,
    includeIfNull: false,
  )


  final num sizeBytes;



      /// The request the file belongs to.
  @JsonKey(
    
    name: r'requestId',
    required: true,
    includeIfNull: false,
  )


  final String requestId;



      /// An event of that same request, when the file belongs to one: the photo taken on closing.
  @JsonKey(
    
    name: r'requestEventId',
    required: false,
    includeIfNull: false,
  )


  final String? requestEventId;





    @override
    bool operator ==(Object other) => identical(this, other) || other is PresignAttachmentDto &&
      other.mime == mime &&
      other.sizeBytes == sizeBytes &&
      other.requestId == requestId &&
      other.requestEventId == requestEventId;

    @override
    int get hashCode =>
        mime.hashCode +
        sizeBytes.hashCode +
        requestId.hashCode +
        requestEventId.hashCode;

  factory PresignAttachmentDto.fromJson(Map<String, dynamic> json) => _$PresignAttachmentDtoFromJson(json);

  Map<String, dynamic> toJson() => _$PresignAttachmentDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum PresignAttachmentDtoMimeEnum {
@JsonValue(r'image/jpeg')
imageSlashJpeg(r'image/jpeg'),
@JsonValue(r'image/png')
imageSlashPng(r'image/png'),
@JsonValue(r'image/webp')
imageSlashWebp(r'image/webp'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const PresignAttachmentDtoMimeEnum(this.value);

final String value;

@override
String toString() => value;
}


