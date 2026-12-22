import 'package:freezed_annotation/freezed_annotation.dart';

part 'event_new_person.freezed.dart';
part 'event_new_person.g.dart';

/// Someone who enters the player's life with an outcome.
@freezed
sealed class EventNewPerson with _$EventNewPerson {
  const factory EventNewPerson({
    required String relationshipTypeId,

    /// Left out, an age that fits the relationship type.
    int? age,
  }) = _EventNewPerson;

  factory EventNewPerson.fromJson(Map<String, dynamic> json) =>
      _$EventNewPersonFromJson(json);
}
