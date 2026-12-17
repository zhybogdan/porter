//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'create_property_dto.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CreatePropertyDto {
  /// Returns a new [CreatePropertyDto] instance.
  CreatePropertyDto({

    required  this.name,

    required  this.address,

    required  this.timezone,
  });

      /// What the managers call this building: \"Riverside 12\".
  @JsonKey(
    
    name: r'name',
    required: true,
    includeIfNull: false,
  )


  final String name;



      /// Free text, one line, as a courier would read it.
  @JsonKey(
    
    name: r'address',
    required: true,
    includeIfNull: false,
  )


  final String address;



      /// IANA zone name, for example `Europe/Kyiv`.
  @JsonKey(
    
    name: r'timezone',
    required: true,
    includeIfNull: false,
  )


  final String timezone;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CreatePropertyDto &&
      other.name == name &&
      other.address == address &&
      other.timezone == timezone;

    @override
    int get hashCode =>
        name.hashCode +
        address.hashCode +
        timezone.hashCode;

  factory CreatePropertyDto.fromJson(Map<String, dynamic> json) => _$CreatePropertyDtoFromJson(json);

  Map<String, dynamic> toJson() => _$CreatePropertyDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

