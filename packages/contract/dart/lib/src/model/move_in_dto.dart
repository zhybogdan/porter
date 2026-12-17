//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'move_in_dto.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class MoveInDto {
  /// Returns a new [MoveInDto] instance.
  MoveInDto({

    required  this.userId,
  });

      /// The resident's user id. Must be a resident of the caller's organization.
  @JsonKey(
    
    name: r'userId',
    required: true,
    includeIfNull: false,
  )


  final String userId;





    @override
    bool operator ==(Object other) => identical(this, other) || other is MoveInDto &&
      other.userId == userId;

    @override
    int get hashCode =>
        userId.hashCode;

  factory MoveInDto.fromJson(Map<String, dynamic> json) => _$MoveInDtoFromJson(json);

  Map<String, dynamic> toJson() => _$MoveInDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

