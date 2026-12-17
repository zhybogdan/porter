//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'update_request_dto.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class UpdateRequestDto {
  /// Returns a new [UpdateRequestDto] instance.
  UpdateRequestDto({

     this.assignedToId,

     this.priority,

     this.dueAt,
  });

      /// A technician of the caller's organization, or `null` to take the technician off. Putting one on an `open` request makes it `assigned`; handing an `in_progress` one to somebody else makes it `assigned` again; taking the technician off makes it `open`. Refused on a closed request.
  @JsonKey(
    
    name: r'assignedToId',
    required: false,
    includeIfNull: false,
  )


  final String? assignedToId;



  @JsonKey(
    
    name: r'priority',
    required: false,
    includeIfNull: false,
  unknownEnumValue: UpdateRequestDtoPriorityEnum.unknownDefaultOpenApi,
  )


  final UpdateRequestDtoPriorityEnum? priority;



      /// When it should be done, set by hand, or `null` for no date. Not derived from the priority (decided 02.12.2026): that would be a rule like \"urgent means four hours\", and nothing tells us what the hours are.
  @JsonKey(
    
    name: r'dueAt',
    required: false,
    includeIfNull: false,
  )


  final DateTime? dueAt;





    @override
    bool operator ==(Object other) => identical(this, other) || other is UpdateRequestDto &&
      other.assignedToId == assignedToId &&
      other.priority == priority &&
      other.dueAt == dueAt;

    @override
    int get hashCode =>
        (assignedToId == null ? 0 : assignedToId.hashCode) +
        priority.hashCode +
        (dueAt == null ? 0 : dueAt.hashCode);

  factory UpdateRequestDto.fromJson(Map<String, dynamic> json) => _$UpdateRequestDtoFromJson(json);

  Map<String, dynamic> toJson() => _$UpdateRequestDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum UpdateRequestDtoPriorityEnum {
@JsonValue(r'low')
low(r'low'),
@JsonValue(r'normal')
normal(r'normal'),
@JsonValue(r'high')
high(r'high'),
@JsonValue(r'urgent')
urgent(r'urgent'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const UpdateRequestDtoPriorityEnum(this.value);

final String value;

@override
String toString() => value;
}


