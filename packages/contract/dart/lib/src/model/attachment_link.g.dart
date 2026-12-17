// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'attachment_link.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AttachmentLinkCWProxy {
  AttachmentLink url(String url);

  AttachmentLink expiresAt(DateTime expiresAt);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AttachmentLink(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AttachmentLink(...).copyWith(id: 12, name: "My name")
  /// ````
  AttachmentLink call({String url, DateTime expiresAt});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfAttachmentLink.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfAttachmentLink.copyWith.fieldName(...)`
class _$AttachmentLinkCWProxyImpl implements _$AttachmentLinkCWProxy {
  const _$AttachmentLinkCWProxyImpl(this._value);

  final AttachmentLink _value;

  @override
  AttachmentLink url(String url) => this(url: url);

  @override
  AttachmentLink expiresAt(DateTime expiresAt) => this(expiresAt: expiresAt);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AttachmentLink(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AttachmentLink(...).copyWith(id: 12, name: "My name")
  /// ````
  AttachmentLink call({
    Object? url = const $CopyWithPlaceholder(),
    Object? expiresAt = const $CopyWithPlaceholder(),
  }) {
    return AttachmentLink(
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

extension $AttachmentLinkCopyWith on AttachmentLink {
  /// Returns a callable class that can be used as follows: `instanceOfAttachmentLink.copyWith(...)` or like so:`instanceOfAttachmentLink.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AttachmentLinkCWProxy get copyWith => _$AttachmentLinkCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AttachmentLink _$AttachmentLinkFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AttachmentLink', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['url', 'expiresAt']);
      final val = AttachmentLink(
        url: $checkedConvert('url', (v) => v as String),
        expiresAt: $checkedConvert(
          'expiresAt',
          (v) => DateTime.parse(v as String),
        ),
      );
      return val;
    });

Map<String, dynamic> _$AttachmentLinkToJson(AttachmentLink instance) =>
    <String, dynamic>{
      'url': instance.url,
      'expiresAt': instance.expiresAt.toIso8601String(),
    };
