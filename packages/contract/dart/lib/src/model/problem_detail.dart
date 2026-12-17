//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:porter_api/src/model/problem_field_error.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'problem_detail.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ProblemDetail {
  /// Returns a new [ProblemDetail] instance.
  ProblemDetail({

    required  this.type,

    required  this.title,

    required  this.status,

     this.detail,

    required  this.instance,

     this.errors,

     this.code,
  });

      /// A URI identifying the problem kind. `about:blank` means \"nothing beyond the status code\", which is the honest answer for plain HTTP errors. A problem that clients must handle specially gets its own URI, and that URI then becomes part of the contract.
  @JsonKey(
    
    name: r'type',
    required: true,
    includeIfNull: false,
  )


  final String type;



  @JsonKey(
    
    name: r'title',
    required: true,
    includeIfNull: false,
  )


  final String title;



  @JsonKey(
    
    name: r'status',
    required: true,
    includeIfNull: false,
  )


  final num status;



  @JsonKey(
    
    name: r'detail',
    required: false,
    includeIfNull: false,
  )


  final String? detail;



      /// The path that produced the problem.
  @JsonKey(
    
    name: r'instance',
    required: true,
    includeIfNull: false,
  )


  final String instance;



  @JsonKey(
    
    name: r'errors',
    required: false,
    includeIfNull: false,
  )


  final List<ProblemFieldError>? errors;



      /// Why, as a word a client can branch on, where the status alone does not say: `not_assignee`, `status_changed`. `detail` is for people and may be reworded; this may not.
  @JsonKey(
    
    name: r'code',
    required: false,
    includeIfNull: false,
  )


  final String? code;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ProblemDetail &&
      other.type == type &&
      other.title == title &&
      other.status == status &&
      other.detail == detail &&
      other.instance == instance &&
      other.errors == errors &&
      other.code == code;

    @override
    int get hashCode =>
        type.hashCode +
        title.hashCode +
        status.hashCode +
        detail.hashCode +
        instance.hashCode +
        errors.hashCode +
        code.hashCode;

  factory ProblemDetail.fromJson(Map<String, dynamic> json) => _$ProblemDetailFromJson(json);

  Map<String, dynamic> toJson() => _$ProblemDetailToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

