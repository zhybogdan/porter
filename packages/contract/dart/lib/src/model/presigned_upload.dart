//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:porter_api/src/model/attachment.dart';
import 'package:porter_api/src/model/upload_instructions.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'presigned_upload.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PresignedUpload {
  /// Returns a new [PresignedUpload] instance.
  PresignedUpload({

    required  this.attachment,

    required  this.upload,
  });

  @JsonKey(
    
    name: r'attachment',
    required: true,
    includeIfNull: false,
  )


  final Attachment attachment;



  @JsonKey(
    
    name: r'upload',
    required: true,
    includeIfNull: false,
  )


  final UploadInstructions upload;





    @override
    bool operator ==(Object other) => identical(this, other) || other is PresignedUpload &&
      other.attachment == attachment &&
      other.upload == upload;

    @override
    int get hashCode =>
        attachment.hashCode +
        upload.hashCode;

  factory PresignedUpload.fromJson(Map<String, dynamic> json) => _$PresignedUploadFromJson(json);

  Map<String, dynamic> toJson() => _$PresignedUploadToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

