import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:alma/core/models/enums/event_appearance_requirement.dart';

part 'relationship_event_appearance.freezed.dart';
part 'relationship_event_appearance.g.dart';

/// Marks a relationship type whose people an event can bring into a life when
/// nobody fits its cast, and when it can.
@freezed
sealed class RelationshipEventAppearance with _$RelationshipEventAppearance {
  const factory RelationshipEventAppearance({
    /// Counts everyone of this type the life ever had, dead or gone included.
    int? maxInLife,
    EventAppearanceRequirement? requires,
  }) = _RelationshipEventAppearance;

  factory RelationshipEventAppearance.fromJson(Map<String, dynamic> json) =>
      _$RelationshipEventAppearanceFromJson(json);
}
