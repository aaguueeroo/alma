import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:alma/core/models/store/life_stage.dart';

part 'store_unlock.freezed.dart';
part 'store_unlock.g.dart';

/// What a life has to reach before it can buy an item. Other rules (a job, a
/// milestone) are added as more optional fields.
@freezed
sealed class StoreUnlock with _$StoreUnlock {
  const factory StoreUnlock({@Default(LifeStage.child) LifeStage lifeStage}) =
      _StoreUnlock;

  factory StoreUnlock.fromJson(Map<String, dynamic> json) =>
      _$StoreUnlockFromJson(json);
}
