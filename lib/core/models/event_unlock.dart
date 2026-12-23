import 'package:freezed_annotation/freezed_annotation.dart';

part 'event_unlock.freezed.dart';
part 'event_unlock.g.dart';

/// When a follow-up was unlocked and who was in the event that unlocked it.
@freezed
sealed class EventUnlock with _$EventUnlock {
  const factory EventUnlock({
    required int year,

    /// Cast slot name to NPC id.
    @Default({}) Map<String, String> castNpcIds,
  }) = _EventUnlock;

  factory EventUnlock.fromJson(Map<String, dynamic> json) =>
      _$EventUnlockFromJson(json);
}
