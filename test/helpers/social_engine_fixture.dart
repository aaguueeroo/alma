import 'package:alma/core/engine/npc_factory.dart';
import 'package:alma/core/engine/social_engine.dart';
import 'package:alma/core/models/action.dart';
import 'package:alma/core/models/name_repository.dart';
import 'package:alma/core/models/social/relationship_type.dart';
import 'package:alma/core/models/social/social_country_config.dart';

import 'asset_files.dart';

/// The real social engine with the game's content files.
SocialEngine buildSocialEngine() {
  const String folder = 'assets/data/social';
  return SocialEngine()..loadData(
    countryConfig: readModels(
      '$folder/social_country_config.json',
      SocialCountryConfig.fromJson,
    ).first,
    relationshipTypes: readModels(
      '$folder/relationship_types.json',
      RelationshipCategory.fromJson,
    ),
    socialActions: readModels(
      '$folder/social_actions.json',
      GameAction.fromJson,
    ),
    npcFactory: NpcFactory()
      ..loadNameRepository(
        NameRepository.fromJson(readJsonMap('$folder/names/default.json')),
      ),
  );
}
