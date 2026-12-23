import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:alma/core/models/enums/npc_role.dart';
import 'package:alma/core/models/npc.dart';
import 'package:alma/core/models/social/relationship_state.dart';
import 'package:alma/app/constants/game_constants.dart';

part 'relationship.freezed.dart';
part 'relationship.g.dart';

@freezed
sealed class Relationship with _$Relationship {
  const Relationship._();

  const factory Relationship({
    required Npc npc,
    @Default(kDefaultRelationshipValue) int value,
    @Default(0) int discoveredTraitCount,
    String? relationshipTypeId,
    @Default(RelationshipState()) RelationshipState metrics,
    @Default(true) bool isActive,
    @Default(false) bool cohabiting,
    @Default([]) List<String> usedActionIds,
    @Default([]) List<String> usedActionIdsThisYear,
    @Default([]) List<String> actionIdsThisYear,
    int? metAt,
  }) = _Relationship;

  factory Relationship.fromJson(Map<String, dynamic> json) =>
      _$RelationshipFromJson(json);

  /// Alive and still part of the player's life.
  bool get isCurrent => isActive && npc.isAlive;

  /// This person's age when the player is [playerAge]. [Npc.age] is the age
  /// they had when they met. Null when it was never known.
  int? ageWhenPlayerIs(int playerAge) {
    final int? age = npc.age;
    if (age == null) return null;
    return age + playerAge - (metAt ?? playerAge);
  }

  /// The same person as another type of relationship. This year's actions
  /// belonged to the old type: [actionIds] are the ones that take their place.
  Relationship changedToType(
    String typeId, {
    List<String> actionIds = const [],
  }) => copyWith(
    relationshipTypeId: typeId,
    npc: npc.copyWith(role: NpcRole.forRelationshipType(typeId)),
    actionIdsThisYear: actionIds,
  );

  /// No longer part of the player's life.
  Relationship ended() => copyWith(isActive: false);

  String get displayTypeId =>
      relationshipTypeId ??
      npc.relationshipTypeId ??
      npc.role.relationshipTypeId;
}
