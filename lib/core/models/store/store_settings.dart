import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:alma/core/models/store/life_stage.dart';
import 'package:alma/core/models/store/store_effect_type.dart';
import 'package:alma/core/models/store/store_home_kind.dart';

part 'store_settings.freezed.dart';
part 'store_settings.g.dart';

@freezed
sealed class StoreSettings with _$StoreSettings {
  const factory StoreSettings({
    /// The age each life stage starts at.
    required Map<LifeStage, int> lifeStages,
    @Default({}) Map<StoreEffectType, double> effectCaps,
    @Default([]) List<StoreHomeKind> homeKinds,
    @Default(0.5) double objectResaleShare,
    @Default(0.05) double homeSellingCostShare,
  }) = _StoreSettings;

  factory StoreSettings.fromJson(Map<String, dynamic> json) =>
      _$StoreSettingsFromJson(json);
}
