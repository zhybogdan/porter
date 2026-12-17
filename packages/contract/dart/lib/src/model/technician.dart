//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'technician.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class Technician {
  /// Returns a new [Technician] instance.
  Technician({

    required  this.id,

    required  this.fullName,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'fullName',
    required: true,
    includeIfNull: false,
  )


  final String fullName;





    @override
    bool operator ==(Object other) => identical(this, other) || other is Technician &&
      other.id == id &&
      other.fullName == fullName;

    @override
    int get hashCode =>
        id.hashCode +
        fullName.hashCode;

  factory Technician.fromJson(Map<String, dynamic> json) => _$TechnicianFromJson(json);

  Map<String, dynamic> toJson() => _$TechnicianToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

