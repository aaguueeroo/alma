import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:alma/core/models/store/store_effect_type.dart';

part 'store_effect.freezed.dart';
part 'store_effect.g.dart';

@freezed
sealed class StoreEffect with _$StoreEffect {
  const StoreEffect._();

  const factory StoreEffect({
    required StoreEffectType type,
    required double value,

    /// Last age at which the effect counts. Null when it always does.
    int? untilAge,

    /// Effects of the same type and group do not add up: only the strongest counts.
    String? exclusiveGroup,
  }) = _StoreEffect;

  bool isExpiredAt(int age) => untilAge != null && age > untilAge!;

  factory StoreEffect.fromJson(Map<String, dynamic> json) =>
      _$StoreEffectFromJson(json);
}
