// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'store_country_config.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_StoreCountryConfig _$StoreCountryConfigFromJson(Map<String, dynamic> json) =>
    _StoreCountryConfig(
      countryCode: json['countryCode'] as String,
      currencySymbol: json['currencySymbol'] as String,
      homeYearlyRate: (json['homeYearlyRate'] as num?)?.toDouble() ?? 0.0,
      homeMinValueShare: (json['homeMinValueShare'] as num?)?.toDouble() ?? 0.0,
    );

Map<String, dynamic> _$StoreCountryConfigToJson(_StoreCountryConfig instance) =>
    <String, dynamic>{
      'countryCode': instance.countryCode,
      'currencySymbol': instance.currencySymbol,
      'homeYearlyRate': instance.homeYearlyRate,
      'homeMinValueShare': instance.homeMinValueShare,
    };
