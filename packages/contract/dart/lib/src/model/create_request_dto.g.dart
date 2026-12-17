// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_request_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CreateRequestDtoCWProxy {
  CreateRequestDto locationKind(CreateRequestDtoLocationKindEnum locationKind);

  CreateRequestDto category(CreateRequestDtoCategoryEnum category);

  CreateRequestDto clientRequestId(String clientRequestId);

  CreateRequestDto propertyId(String propertyId);

  CreateRequestDto unitId(String? unitId);

  CreateRequestDto title(String title);

  CreateRequestDto description(String? description);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CreateRequestDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CreateRequestDto(...).copyWith(id: 12, name: "My name")
  /// ````
  CreateRequestDto call({
    CreateRequestDtoLocationKindEnum locationKind,
    CreateRequestDtoCategoryEnum category,
    String clientRequestId,
    String propertyId,
    String? unitId,
    String title,
    String? description,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCreateRequestDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCreateRequestDto.copyWith.fieldName(...)`
class _$CreateRequestDtoCWProxyImpl implements _$CreateRequestDtoCWProxy {
  const _$CreateRequestDtoCWProxyImpl(this._value);

  final CreateRequestDto _value;

  @override
  CreateRequestDto locationKind(
    CreateRequestDtoLocationKindEnum locationKind,
  ) => this(locationKind: locationKind);

  @override
  CreateRequestDto category(CreateRequestDtoCategoryEnum category) =>
      this(category: category);

  @override
  CreateRequestDto clientRequestId(String clientRequestId) =>
      this(clientRequestId: clientRequestId);

  @override
  CreateRequestDto propertyId(String propertyId) =>
      this(propertyId: propertyId);

  @override
  CreateRequestDto unitId(String? unitId) => this(unitId: unitId);

  @override
  CreateRequestDto title(String title) => this(title: title);

  @override
  CreateRequestDto description(String? description) =>
      this(description: description);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CreateRequestDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CreateRequestDto(...).copyWith(id: 12, name: "My name")
  /// ````
  CreateRequestDto call({
    Object? locationKind = const $CopyWithPlaceholder(),
    Object? category = const $CopyWithPlaceholder(),
    Object? clientRequestId = const $CopyWithPlaceholder(),
    Object? propertyId = const $CopyWithPlaceholder(),
    Object? unitId = const $CopyWithPlaceholder(),
    Object? title = const $CopyWithPlaceholder(),
    Object? description = const $CopyWithPlaceholder(),
  }) {
    return CreateRequestDto(
      locationKind: locationKind == const $CopyWithPlaceholder()
          ? _value.locationKind
          // ignore: cast_nullable_to_non_nullable
          : locationKind as CreateRequestDtoLocationKindEnum,
      category: category == const $CopyWithPlaceholder()
          ? _value.category
          // ignore: cast_nullable_to_non_nullable
          : category as CreateRequestDtoCategoryEnum,
      clientRequestId: clientRequestId == const $CopyWithPlaceholder()
          ? _value.clientRequestId
          // ignore: cast_nullable_to_non_nullable
          : clientRequestId as String,
      propertyId: propertyId == const $CopyWithPlaceholder()
          ? _value.propertyId
          // ignore: cast_nullable_to_non_nullable
          : propertyId as String,
      unitId: unitId == const $CopyWithPlaceholder()
          ? _value.unitId
          // ignore: cast_nullable_to_non_nullable
          : unitId as String?,
      title: title == const $CopyWithPlaceholder()
          ? _value.title
          // ignore: cast_nullable_to_non_nullable
          : title as String,
      description: description == const $CopyWithPlaceholder()
          ? _value.description
          // ignore: cast_nullable_to_non_nullable
          : description as String?,
    );
  }
}

extension $CreateRequestDtoCopyWith on CreateRequestDto {
  /// Returns a callable class that can be used as follows: `instanceOfCreateRequestDto.copyWith(...)` or like so:`instanceOfCreateRequestDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CreateRequestDtoCWProxy get copyWith => _$CreateRequestDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CreateRequestDto _$CreateRequestDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CreateRequestDto', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'locationKind',
          'category',
          'clientRequestId',
          'propertyId',
          'title',
        ],
      );
      final val = CreateRequestDto(
        locationKind: $checkedConvert(
          'locationKind',
          (v) => $enumDecode(
            _$CreateRequestDtoLocationKindEnumEnumMap,
            v,
            unknownValue:
                CreateRequestDtoLocationKindEnum.unknownDefaultOpenApi,
          ),
        ),
        category: $checkedConvert(
          'category',
          (v) => $enumDecode(
            _$CreateRequestDtoCategoryEnumEnumMap,
            v,
            unknownValue: CreateRequestDtoCategoryEnum.unknownDefaultOpenApi,
          ),
        ),
        clientRequestId: $checkedConvert('clientRequestId', (v) => v as String),
        propertyId: $checkedConvert('propertyId', (v) => v as String),
        unitId: $checkedConvert('unitId', (v) => v as String?),
        title: $checkedConvert('title', (v) => v as String),
        description: $checkedConvert('description', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$CreateRequestDtoToJson(CreateRequestDto instance) =>
    <String, dynamic>{
      'locationKind':
          _$CreateRequestDtoLocationKindEnumEnumMap[instance.locationKind]!,
      'category': _$CreateRequestDtoCategoryEnumEnumMap[instance.category]!,
      'clientRequestId': instance.clientRequestId,
      'propertyId': instance.propertyId,
      'unitId': ?instance.unitId,
      'title': instance.title,
      'description': ?instance.description,
    };

const _$CreateRequestDtoLocationKindEnumEnumMap = {
  CreateRequestDtoLocationKindEnum.unit: 'unit',
  CreateRequestDtoLocationKindEnum.commonArea: 'common_area',
  CreateRequestDtoLocationKindEnum.parking: 'parking',
  CreateRequestDtoLocationKindEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};

const _$CreateRequestDtoCategoryEnumEnumMap = {
  CreateRequestDtoCategoryEnum.plumbing: 'plumbing',
  CreateRequestDtoCategoryEnum.electrical: 'electrical',
  CreateRequestDtoCategoryEnum.heating: 'heating',
  CreateRequestDtoCategoryEnum.appliances: 'appliances',
  CreateRequestDtoCategoryEnum.commonAreas: 'common_areas',
  CreateRequestDtoCategoryEnum.other: 'other',
  CreateRequestDtoCategoryEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
