// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'problem_field_error.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ProblemFieldErrorCWProxy {
  ProblemFieldError field(String field);

  ProblemFieldError message(String message);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ProblemFieldError(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ProblemFieldError(...).copyWith(id: 12, name: "My name")
  /// ````
  ProblemFieldError call({String field, String message});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfProblemFieldError.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfProblemFieldError.copyWith.fieldName(...)`
class _$ProblemFieldErrorCWProxyImpl implements _$ProblemFieldErrorCWProxy {
  const _$ProblemFieldErrorCWProxyImpl(this._value);

  final ProblemFieldError _value;

  @override
  ProblemFieldError field(String field) => this(field: field);

  @override
  ProblemFieldError message(String message) => this(message: message);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ProblemFieldError(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ProblemFieldError(...).copyWith(id: 12, name: "My name")
  /// ````
  ProblemFieldError call({
    Object? field = const $CopyWithPlaceholder(),
    Object? message = const $CopyWithPlaceholder(),
  }) {
    return ProblemFieldError(
      field: field == const $CopyWithPlaceholder()
          ? _value.field
          // ignore: cast_nullable_to_non_nullable
          : field as String,
      message: message == const $CopyWithPlaceholder()
          ? _value.message
          // ignore: cast_nullable_to_non_nullable
          : message as String,
    );
  }
}

extension $ProblemFieldErrorCopyWith on ProblemFieldError {
  /// Returns a callable class that can be used as follows: `instanceOfProblemFieldError.copyWith(...)` or like so:`instanceOfProblemFieldError.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ProblemFieldErrorCWProxy get copyWith =>
      _$ProblemFieldErrorCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProblemFieldError _$ProblemFieldErrorFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ProblemFieldError', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['field', 'message']);
      final val = ProblemFieldError(
        field: $checkedConvert('field', (v) => v as String),
        message: $checkedConvert('message', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$ProblemFieldErrorToJson(ProblemFieldError instance) =>
    <String, dynamic>{'field': instance.field, 'message': instance.message};
