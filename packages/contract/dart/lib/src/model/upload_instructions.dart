//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'upload_instructions.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class UploadInstructions {
  /// Returns a new [UploadInstructions] instance.
  UploadInstructions({

    required  this.method,

    required  this.headers,

    required  this.url,

    required  this.expiresAt,
  });

  @JsonKey(
    
    name: r'method',
    required: true,
    includeIfNull: false,
  unknownEnumValue: UploadInstructionsMethodEnum.unknownDefaultOpenApi,
  )


  final UploadInstructionsMethodEnum method;



      /// Headers the upload must carry exactly as given. They are part of the signature: another type or size and the storage refuses the file.
  @JsonKey(
    
    name: r'headers',
    required: true,
    includeIfNull: false,
  )


  final Map<String, String> headers;



      /// Signed: no credentials of ours travel with it, and it works once per object.
  @JsonKey(
    
    name: r'url',
    required: true,
    includeIfNull: false,
  )


  final String url;



  @JsonKey(
    
    name: r'expiresAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime expiresAt;





    @override
    bool operator ==(Object other) => identical(this, other) || other is UploadInstructions &&
      other.method == method &&
      other.headers == headers &&
      other.url == url &&
      other.expiresAt == expiresAt;

    @override
    int get hashCode =>
        method.hashCode +
        headers.hashCode +
        url.hashCode +
        expiresAt.hashCode;

  factory UploadInstructions.fromJson(Map<String, dynamic> json) => _$UploadInstructionsFromJson(json);

  Map<String, dynamic> toJson() => _$UploadInstructionsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum UploadInstructionsMethodEnum {
@JsonValue(r'PUT')
PUT(r'PUT'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const UploadInstructionsMethodEnum(this.value);

final String value;

@override
String toString() => value;
}


