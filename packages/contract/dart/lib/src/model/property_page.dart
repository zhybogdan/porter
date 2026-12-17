//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:porter_api/src/model/property.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'property_page.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PropertyPage {
  /// Returns a new [PropertyPage] instance.
  PropertyPage({

    required  this.items,

    required  this.nextCursor,
  });

  @JsonKey(
    
    name: r'items',
    required: true,
    includeIfNull: false,
  )


  final List<Property> items;



      /// Pass back as `?cursor=` for the next page. Null on the last one, which is how a client knows to stop -- rather than by seeing fewer rows than it asked for, which is also true of a full last page.
  @JsonKey(
    
    name: r'nextCursor',
    required: true,
    includeIfNull: true,
  )


  final String? nextCursor;





    @override
    bool operator ==(Object other) => identical(this, other) || other is PropertyPage &&
      other.items == items &&
      other.nextCursor == nextCursor;

    @override
    int get hashCode =>
        items.hashCode +
        (nextCursor == null ? 0 : nextCursor.hashCode);

  factory PropertyPage.fromJson(Map<String, dynamic> json) => _$PropertyPageFromJson(json);

  Map<String, dynamic> toJson() => _$PropertyPageToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

