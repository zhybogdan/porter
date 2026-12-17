//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'create_unit_dto.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CreateUnitDto {
  /// Returns a new [CreateUnitDto] instance.
  CreateUnitDto({

    required  this.label,
  });

      /// As written on the door: \"12B\", \"Penthouse\", \"Unit 4 (rear)\".
  @JsonKey(
    
    name: r'label',
    required: true,
    includeIfNull: false,
  )


  final String label;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CreateUnitDto &&
      other.label == label;

    @override
    int get hashCode =>
        label.hashCode;

  factory CreateUnitDto.fromJson(Map<String, dynamic> json) => _$CreateUnitDtoFromJson(json);

  Map<String, dynamic> toJson() => _$CreateUnitDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

