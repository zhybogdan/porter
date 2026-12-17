//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// What this user is allowed to do.
enum UserRole {
  @JsonValue(r'manager')
  manager(r'manager'),
  @JsonValue(r'technician')
  technician(r'technician'),
  @JsonValue(r'resident')
  resident(r'resident'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const UserRole(this.value);

  final String value;

  @override
  String toString() => value;
}
