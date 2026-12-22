import 'package:freezed_annotation/freezed_annotation.dart';

part 'event_cast_slot.freezed.dart';
part 'event_cast_slot.g.dart';

/// Who can fill a named slot of an event's cast.
@freezed
sealed class EventCastSlot with _$EventCastSlot {
  const EventCastSlot._();

  const factory EventCastSlot({
    /// Any of these relationship types. Leave it empty only in a follow-up
    /// whose slot always comes from the event that unlocked it.
    @Default([]) List<String> relationshipTypeIds,
    int? minValue,
    int? maxValue,

    /// The person's own age. Someone whose age is unknown fits no age limit.
    int? minAge,
    int? maxAge,

    /// Whether the person lives with the player. Null when it doesn't matter.
    bool? cohabiting,

    /// When nobody fits, the event brings someone new of the first type.
    @Default(false) bool createIfMissing,
  }) = _EventCastSlot;

  factory EventCastSlot.fromJson(Map<String, dynamic> json) =>
      _$EventCastSlotFromJson(json);

  bool acceptsCohabiting(bool isCohabiting) =>
      cohabiting == null || cohabiting == isCohabiting;

  bool acceptsValue(int value) => _isWithin(value, minValue, maxValue);

  /// An unknown age is only within no limits at all.
  bool acceptsAge(int? age) => _isWithin(age, minAge, maxAge);

  static bool _isWithin(int? value, int? min, int? max) {
    if (min == null && max == null) return true;
    return value != null &&
        (min == null || value >= min) &&
        (max == null || value <= max);
  }
}
