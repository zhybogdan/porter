// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'move_in_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$MoveInDtoCWProxy {
  MoveInDto userId(String userId);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `MoveInDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// MoveInDto(...).copyWith(id: 12, name: "My name")
  /// ````
  MoveInDto call({String userId});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfMoveInDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfMoveInDto.copyWith.fieldName(...)`
class _$MoveInDtoCWProxyImpl implements _$MoveInDtoCWProxy {
  const _$MoveInDtoCWProxyImpl(this._value);

  final MoveInDto _value;

  @override
  MoveInDto userId(String userId) => this(userId: userId);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `MoveInDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// MoveInDto(...).copyWith(id: 12, name: "My name")
  /// ````
  MoveInDto call({Object? userId = const $CopyWithPlaceholder()}) {
    return MoveInDto(
      userId: userId == const $CopyWithPlaceholder()
          ? _value.userId
          // ignore: cast_nullable_to_non_nullable
          : userId as String,
    );
  }
}

extension $MoveInDtoCopyWith on MoveInDto {
  /// Returns a callable class that can be used as follows: `instanceOfMoveInDto.copyWith(...)` or like so:`instanceOfMoveInDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$MoveInDtoCWProxy get copyWith => _$MoveInDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MoveInDto _$MoveInDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('MoveInDto', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['userId']);
      final val = MoveInDto(
        userId: $checkedConvert('userId', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$MoveInDtoToJson(MoveInDto instance) => <String, dynamic>{
  'userId': instance.userId,
};
