//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'accept_invite_dto.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AcceptInviteDto {
  /// Returns a new [AcceptInviteDto] instance.
  AcceptInviteDto({

    required  this.fullName,

    required  this.password,
  });

      /// As the person wants to be addressed.
  @JsonKey(
    
    name: r'fullName',
    required: true,
    includeIfNull: false,
  )


  final String fullName;



      /// At least 15 characters.
  @JsonKey(
    
    name: r'password',
    required: true,
    includeIfNull: false,
  )


  final String password;





    @override
    bool operator ==(Object other) => identical(this, other) || other is AcceptInviteDto &&
      other.fullName == fullName &&
      other.password == password;

    @override
    int get hashCode =>
        fullName.hashCode +
        password.hashCode;

  factory AcceptInviteDto.fromJson(Map<String, dynamic> json) => _$AcceptInviteDtoFromJson(json);

  Map<String, dynamic> toJson() => _$AcceptInviteDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

