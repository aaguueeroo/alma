import 'package:freezed_annotation/freezed_annotation.dart';

part 'event_cast_slot.freezed.dart';
part 'event_cast_slot.g.dart';

/// Who can fill a named slot of an event's cast.
@freezed
sealed class EventCastSlot with _$EventCastSlot {
  const factory EventCastSlot({
    /// Any of these relationship types. Leave it empty only in a follow-up
    /// whose slot always comes from the event that unlocked it.
    @Default([]) List<String> relationshipTypeIds,
    int? minValue,
    int? maxValue,

    /// The person's own age. Someone whose age is unknown fits no age limit.
    int? minAge,
    int? maxAge,

    /// When nobody fits, the event brings someone new of the first type.
    @Default(false) bool createIfMissing,
  }) = _EventCastSlot;

  factory EventCastSlot.fromJson(Map<String, dynamic> json) =>
      _$EventCastSlotFromJson(json);
}
