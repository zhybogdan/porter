//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'request_counts.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RequestCounts {
  /// Returns a new [RequestCounts] instance.
  RequestCounts({

    required  this.active,

    required  this.overdue,

    required  this.unassigned,

    required  this.urgent,
  });

      /// Requests still in work.
  @JsonKey(
    
    name: r'active',
    required: true,
    includeIfNull: false,
  )


  final num active;



      /// Still in work, and `dueAt` has passed.
  @JsonKey(
    
    name: r'overdue',
    required: true,
    includeIfNull: false,
  )


  final num overdue;



      /// Still in work, and nobody is assigned.
  @JsonKey(
    
    name: r'unassigned',
    required: true,
    includeIfNull: false,
  )


  final num unassigned;



      /// Still in work, with priority `urgent`.
  @JsonKey(
    
    name: r'urgent',
    required: true,
    includeIfNull: false,
  )


  final num urgent;





    @override
    bool operator ==(Object other) => identical(this, other) || other is RequestCounts &&
      other.active == active &&
      other.overdue == overdue &&
      other.unassigned == unassigned &&
      other.urgent == urgent;

    @override
    int get hashCode =>
        active.hashCode +
        overdue.hashCode +
        unassigned.hashCode +
        urgent.hashCode;

  factory RequestCounts.fromJson(Map<String, dynamic> json) => _$RequestCountsFromJson(json);

  Map<String, dynamic> toJson() => _$RequestCountsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

