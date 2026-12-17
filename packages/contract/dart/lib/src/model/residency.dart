//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'residency.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class Residency {
  /// Returns a new [Residency] instance.
  Residency({

    required  this.movedOutAt,

    required  this.id,

    required  this.unitId,

    required  this.userId,

    required  this.movedInAt,
  });

      /// Null while they still live there.
  @JsonKey(
    
    name: r'movedOutAt',
    required: true,
    includeIfNull: true,
  )


  final DateTime? movedOutAt;



  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'unitId',
    required: true,
    includeIfNull: false,
  )


  final String unitId;



  @JsonKey(
    
    name: r'userId',
    required: true,
    includeIfNull: false,
  )


  final String userId;



  @JsonKey(
    
    name: r'movedInAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime movedInAt;





    @override
    bool operator ==(Object other) => identical(this, other) || other is Residency &&
      other.movedOutAt == movedOutAt &&
      other.id == id &&
      other.unitId == unitId &&
      other.userId == userId &&
      other.movedInAt == movedInAt;

    @override
    int get hashCode =>
        (movedOutAt == null ? 0 : movedOutAt.hashCode) +
        id.hashCode +
        unitId.hashCode +
        userId.hashCode +
        movedInAt.hashCode;

  factory Residency.fromJson(Map<String, dynamic> json) => _$ResidencyFromJson(json);

  Map<String, dynamic> toJson() => _$ResidencyToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

