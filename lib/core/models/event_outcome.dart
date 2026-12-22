import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:alma/core/models/event_consequences.dart';

part 'event_outcome.freezed.dart';
part 'event_outcome.g.dart';

/// One way a choice can turn out. [weight] is relative to the choice's others.
@freezed
sealed class EventOutcome with _$EventOutcome {
  const factory EventOutcome({
    @Default(1.0) double weight,
    String? resultDialogText,
    String? logMessage,
    @Default(EventConsequences()) EventConsequences consequences,
  }) = _EventOutcome;

  factory EventOutcome.fromJson(Map<String, dynamic> json) =>
      _$EventOutcomeFromJson(json);
}
