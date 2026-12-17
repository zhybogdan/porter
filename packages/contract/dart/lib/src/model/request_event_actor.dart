//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:porter_api/src/model/user_role.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'request_event_actor.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RequestEventActor {
  /// Returns a new [RequestEventActor] instance.
  RequestEventActor({

    required  this.role,

    required  this.fullName,
  });

  @JsonKey(
    
    name: r'role',
    required: true,
    includeIfNull: false,
  unknownEnumValue: UserRole.unknownDefaultOpenApi,
  )


  final UserRole role;



  @JsonKey(
    
    name: r'fullName',
    required: true,
    includeIfNull: false,
  )


  final String fullName;





    @override
    bool operator ==(Object other) => identical(this, other) || other is RequestEventActor &&
      other.role == role &&
      other.fullName == fullName;

    @override
    int get hashCode =>
        role.hashCode +
        fullName.hashCode;

  factory RequestEventActor.fromJson(Map<String, dynamic> json) => _$RequestEventActorFromJson(json);

  Map<String, dynamic> toJson() => _$RequestEventActorToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

