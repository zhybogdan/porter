//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:porter_api/src/model/technician.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'technician_list.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class TechnicianList {
  /// Returns a new [TechnicianList] instance.
  TechnicianList({

    required  this.items,
  });

  @JsonKey(
    
    name: r'items',
    required: true,
    includeIfNull: false,
  )


  final List<Technician> items;





    @override
    bool operator ==(Object other) => identical(this, other) || other is TechnicianList &&
      other.items == items;

    @override
    int get hashCode =>
        items.hashCode;

  factory TechnicianList.fromJson(Map<String, dynamic> json) => _$TechnicianListFromJson(json);

  Map<String, dynamic> toJson() => _$TechnicianListToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

