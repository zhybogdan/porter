// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'upload_instructions.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$UploadInstructionsCWProxy {
  UploadInstructions method(UploadInstructionsMethodEnum method);

  UploadInstructions headers(Map<String, String> headers);

  UploadInstructions url(String url);

  UploadInstructions expiresAt(DateTime expiresAt);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `UploadInstructions(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// UploadInstructions(...).copyWith(id: 12, name: "My name")
  /// ````
  UploadInstructions call({
    UploadInstructionsMethodEnum method,
    Map<String, String> headers,
    String url,
    DateTime expiresAt,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfUploadInstructions.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfUploadInstructions.copyWith.fieldName(...)`
class _$UploadInstructionsCWProxyImpl implements _$UploadInstructionsCWProxy {
  const _$UploadInstructionsCWProxyImpl(this._value);

  final UploadInstructions _value;

  @override
  UploadInstructions method(UploadInstructionsMethodEnum method) =>
      this(method: method);

  @override
  UploadInstructions headers(Map<String, String> headers) =>
      this(headers: headers);

  @override
  UploadInstructions url(String url) => this(url: url);

  @override
  UploadInstructions expiresAt(DateTime expiresAt) =>
      this(expiresAt: expiresAt);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `UploadInstructions(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// UploadInstructions(...).copyWith(id: 12, name: "My name")
  /// ````
  UploadInstructions call({
    Object? method = const $CopyWithPlaceholder(),
    Object? headers = const $CopyWithPlaceholder(),
    Object? url = const $CopyWithPlaceholder(),
    Object? expiresAt = const $CopyWithPlaceholder(),
  }) {
    return UploadInstructions(
      method: method == const $CopyWithPlaceholder()
          ? _value.method
          // ignore: cast_nullable_to_non_nullable
          : method as UploadInstructionsMethodEnum,
      headers: headers == const $CopyWithPlaceholder()
          ? _value.headers
          // ignore: cast_nullable_to_non_nullable
          : headers as Map<String, String>,
      url: url == const $CopyWithPlaceholder()
          ? _value.url
          // ignore: cast_nullable_to_non_nullable
          : url as String,
      expiresAt: expiresAt == const $CopyWithPlaceholder()
          ? _value.expiresAt
          // ignore: cast_nullable_to_non_nullable
          : expiresAt as DateTime,
    );
  }
}

extension $UploadInstructionsCopyWith on UploadInstructions {
  /// Returns a callable class that can be used as follows: `instanceOfUploadInstructions.copyWith(...)` or like so:`instanceOfUploadInstructions.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$UploadInstructionsCWProxy get copyWith =>
      _$UploadInstructionsCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UploadInstructions _$UploadInstructionsFromJson(Map<String, dynamic> json) =>
    $checkedCreate('UploadInstructions', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['method', 'headers', 'url', 'expiresAt'],
      );
      final val = UploadInstructions(
        method: $checkedConvert(
          'method',
          (v) => $enumDecode(
            _$UploadInstructionsMethodEnumEnumMap,
            v,
            unknownValue: UploadInstructionsMethodEnum.unknownDefaultOpenApi,
          ),
        ),
        headers: $checkedConvert(
          'headers',
          (v) => Map<String, String>.from(v as Map),
        ),
        url: $checkedConvert('url', (v) => v as String),
        expiresAt: $checkedConvert(
          'expiresAt',
          (v) => DateTime.parse(v as String),
        ),
      );
      return val;
    });

Map<String, dynamic> _$UploadInstructionsToJson(UploadInstructions instance) =>
    <String, dynamic>{
      'method': _$UploadInstructionsMethodEnumEnumMap[instance.method]!,
      'headers': instance.headers,
      'url': instance.url,
      'expiresAt': instance.expiresAt.toIso8601String(),
    };

const _$UploadInstructionsMethodEnumEnumMap = {
  UploadInstructionsMethodEnum.PUT: 'PUT',
  UploadInstructionsMethodEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
