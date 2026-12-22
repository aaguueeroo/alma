import 'package:freezed_annotation/freezed_annotation.dart';

part 'store_country_config.freezed.dart';
part 'store_country_config.g.dart';

@freezed
sealed class StoreCountryConfig with _$StoreCountryConfig {
  const factory StoreCountryConfig({
    required String countryCode,
    required String currencySymbol,

    /// How much the value of an owned home changes each year.
    @Default(0.0) double homeYearlyRate,

    /// The value of a home never goes under this share of its price.
    @Default(0.0) double homeMinValueShare,
  }) = _StoreCountryConfig;

  factory StoreCountryConfig.fromJson(Map<String, dynamic> json) =>
      _$StoreCountryConfigFromJson(json);
}
