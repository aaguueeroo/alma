import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:alma/core/models/event_outcome.dart';

part 'event_option.freezed.dart';
part 'event_option.g.dart';

@freezed
sealed class EventOption with _$EventOption {
  const factory EventOption({
    required String description,
    required List<EventOutcome> outcomes,
  }) = _EventOption;

  factory EventOption.fromJson(Map<String, dynamic> json) =>
      _$EventOptionFromJson(_withOutcomes(json));
}

/// Mods and saved lives may still have the old format, where the choice itself
/// carries the fields of its only outcome.
Map<String, dynamic> _withOutcomes(Map<String, dynamic> json) {
  if (json.containsKey('outcomes')) return json;
  return {
    'description': json['description'],
    'outcomes': [json],
  };
}
