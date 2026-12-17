//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'problem_field_error.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ProblemFieldError {
  /// Returns a new [ProblemFieldError] instance.
  ProblemFieldError({

    required  this.field,

    required  this.message,
  });

      /// Dotted path of the field that failed, e.g. `unit.label`.
  @JsonKey(
    
    name: r'field',
    required: true,
    includeIfNull: false,
  )


  final String field;



  @JsonKey(
    
    name: r'message',
    required: true,
    includeIfNull: false,
  )


  final String message;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ProblemFieldError &&
      other.field == field &&
      other.message == message;

    @override
    int get hashCode =>
        field.hashCode +
        message.hashCode;

  factory ProblemFieldError.fromJson(Map<String, dynamic> json) => _$ProblemFieldErrorFromJson(json);

  Map<String, dynamic> toJson() => _$ProblemFieldErrorToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

