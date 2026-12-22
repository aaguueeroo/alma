import 'package:alma/core/models/life.dart';
import 'package:alma/core/models/social/relationship.dart';

/// The people of a life. Lives keep them in [LifeState.socialState]; the ones
/// created before it existed, and the starting ones, also in
/// [LifeState.relationships].
extension LifeRelationships on LifeState {
  List<Relationship> get knownRelationships =>
      socialState?.relationships ?? relationships;

  LifeState withUpdatedRelationship(
    String npcId,
    Relationship Function(Relationship) update,
  ) {
    List<Relationship> updateIn(List<Relationship> all) => all
        .map((Relationship r) => r.npc.id == npcId ? update(r) : r)
        .toList();
    return copyWith(
      relationships: updateIn(relationships),
      socialState: socialState?.copyWith(
        relationships: updateIn(socialState!.relationships),
      ),
    );
  }
}
