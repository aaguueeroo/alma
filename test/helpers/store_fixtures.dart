import 'package:alma/app/constants/time_constants.dart';
import 'package:alma/core/engine/store/store_engine.dart';
import 'package:alma/core/engine/store/store_year_end.dart';
import 'package:alma/core/models/enums/log_category.dart';
import 'package:alma/core/models/game_log.dart';
import 'package:alma/core/models/health/health_predisposition.dart';
import 'package:alma/core/models/health/health_state.dart';
import 'package:alma/core/models/hidden_metrics.dart';
import 'package:alma/core/models/life.dart';
import 'package:alma/core/models/skill.dart';
import 'package:alma/core/models/store/life_stage.dart';
import 'package:alma/core/models/store/life_store_state.dart';
import 'package:alma/core/models/store/owned_store_item.dart';
import 'package:alma/core/models/store/store_catalogue.dart';
import 'package:alma/core/models/store/store_country_config.dart';
import 'package:alma/core/models/store/store_effect.dart';
import 'package:alma/core/models/store/store_effect_type.dart';
import 'package:alma/core/models/store/store_home_kind.dart';
import 'package:alma/core/models/store/store_item.dart';
import 'package:alma/core/models/store/store_item_kind.dart';
import 'package:alma/core/models/store/store_settings.dart';
import 'package:alma/core/models/store/store_shelf.dart';
import 'package:alma/core/models/store/store_state.dart';
import 'package:alma/core/models/store/store_unlock.dart';

const String kHouseKind = 'house';

StoreItem testItem(
  String id, {
  StoreItemKind kind = StoreItemKind.object,
  StoreShelf shelf = StoreShelf.work,
  LifeStage stage = LifeStage.child,
  int price = 0,
  int yearlyCost = 0,
  int? lastsYears,
  int spaces = 0,
  List<String> homeKinds = const [],
  int spacesNeeded = 0,
  String? requiredHomeKind,
  List<StoreEffect> effects = const [],
}) => StoreItem(
  id: id,
  name: '${id[0].toUpperCase()}${id.substring(1)}',
  nameWithArticle: 'a $id',
  description: 'About the $id.',
  shelf: shelf,
  kind: kind,
  unlock: StoreUnlock(lifeStage: stage),
  price: price,
  yearlyCost: yearlyCost,
  lastsYears: lastsYears,
  spaces: spaces,
  homeKinds: homeKinds,
  spacesNeeded: spacesNeeded,
  requiredHomeKind: requiredHomeKind,
  effects: effects,
);

StoreEffect effectOf(
  StoreEffectType type,
  double value, {
  int? untilAge,
  String? group,
}) => StoreEffect(
  type: type,
  value: value,
  untilAge: untilAge,
  exclusiveGroup: group,
);

/// A small catalogue with round numbers, so tests don't depend on the balance
/// of the real one.
final StoreItem room = testItem(
  'room',
  kind: StoreItemKind.rentedHome,
  shelf: StoreShelf.home,
  stage: LifeStage.adult,
  yearlyCost: 1000,
);
final StoreItem flat = testItem(
  'flat',
  kind: StoreItemKind.rentedHome,
  shelf: StoreShelf.home,
  stage: LifeStage.adult,
  yearlyCost: 5000,
  spaces: 2,
  effects: [effectOf(StoreEffectType.stress, -2)],
);
final StoreItem house = testItem(
  'house',
  kind: StoreItemKind.ownedHome,
  shelf: StoreShelf.home,
  stage: LifeStage.adult,
  price: 100000,
  yearlyCost: 2000,
  spaces: 5,
  homeKinds: const [kHouseKind],
);
final StoreItem mansion = testItem(
  'mansion',
  kind: StoreItemKind.ownedHome,
  shelf: StoreShelf.home,
  stage: LifeStage.adult,
  price: 200000,
  yearlyCost: 3000,
  spaces: 8,
  homeKinds: const [kHouseKind],
);
final StoreItem office = testItem('office', price: 1000, spacesNeeded: 1);
final StoreItem library = testItem('library', price: 2000, spacesNeeded: 2);
final StoreItem garden = testItem(
  'garden',
  price: 4000,
  spacesNeeded: 2,
  requiredHomeKind: kHouseKind,
);
final StoreItem laptop = testItem(
  'laptop',
  stage: LifeStage.teenager,
  price: 1500,
  lastsYears: 5,
  effects: [effectOf(StoreEffectType.workPerformance, 3)],
);
final StoreItem car = testItem(
  'car',
  price: 20000,
  yearlyCost: 1000,
  lastsYears: 10,
  effects: [effectOf(StoreEffectType.freeDays, 8)],
);
final StoreItem books = testItem(
  'books',
  shelf: StoreShelf.study,
  price: 30,
  effects: [effectOf(StoreEffectType.studyPerformance, 2, untilAge: 11)],
);
final StoreItem gym = testItem(
  'gym',
  kind: StoreItemKind.membership,
  shelf: StoreShelf.health,
  yearlyCost: 600,
  effects: [
    effectOf(StoreEffectType.physical, 1),
    effectOf(StoreEffectType.slowerDecline, 15, group: 'gym'),
  ],
);
final StoreItem weights = testItem(
  'weights',
  shelf: StoreShelf.health,
  price: 500,
  effects: [
    effectOf(StoreEffectType.physical, 1.5),
    effectOf(StoreEffectType.slowerDecline, 20, group: 'gym'),
  ],
);
final StoreItem kitchen = testItem(
  'kitchen',
  shelf: StoreShelf.health,
  price: 800,
  effects: [effectOf(StoreEffectType.slowerDecline, 10)],
);
final StoreItem tools = testItem(
  'tools',
  price: 3000,
  effects: [effectOf(StoreEffectType.workPerformance, 11)],
);

final List<StoreItem> testItems = [
  room,
  flat,
  house,
  mansion,
  office,
  library,
  garden,
  laptop,
  car,
  books,
  gym,
  weights,
  kitchen,
  tools,
];

const StoreSettings testSettings = StoreSettings(
  lifeStages: {
    LifeStage.child: 0,
    LifeStage.teenager: 12,
    LifeStage.adult: 18,
    LifeStage.senior: 65,
  },
  effectCaps: {
    StoreEffectType.workPerformance: 12,
    StoreEffectType.studyPerformance: 12,
    StoreEffectType.freeDays: 15,
    StoreEffectType.slowerDecline: 40,
  },
  homeKinds: [StoreHomeKind(id: kHouseKind, nameWithArticle: 'a house')],
);

const StoreCountryConfig testCountry = StoreCountryConfig(
  countryCode: 'default',
  currencySymbol: r'$',
  homeYearlyRate: 0.02,
);

StoreCatalogue testCatalogue({StoreCountryConfig country = testCountry}) =>
    StoreCatalogue(items: testItems, settings: testSettings, country: country);

StoreEngine testStoreEngine({StoreCountryConfig country = testCountry}) =>
    StoreEngine()..loadCatalogue(testCatalogue(country: country));

/// The year end of the store alone, in a year that takes no health.
LifeState endStoreYear(StoreEngine engine, LifeState life) {
  final StoreYearEnd yearEnd = engine.startYearEnd(life);
  final LifeState state = yearEnd.state;
  return engine.finishYearEnd(state, yearEnd, state.healthState);
}

LifeState testLife({
  int money = 0,
  int age = 30,
  int currentYear = 31,
  StoreItem? home,
  List<StoreItem> owned = const [],
  int boughtYear = 31,
}) {
  OwnedStoreItem own(StoreItem item) => OwnedStoreItem(
    itemId: item.id,
    pricePaid: item.price,
    boughtYear: boughtYear,
  );
  return LifeState(
    currentYear: currentYear,
    age: age,
    health: 80,
    money: money,
    timeRemaining: kDaysPerYear,
    skills: const SkillSet(),
    traits: const [],
    habits: const [],
    relationships: const [],
    sections: const [],
    hiddenMetrics: const HiddenMetrics(),
    healthState: const HealthState(
      physicalHealth: 50,
      mentalHealth: 50,
      stress: 50,
      predisposition: HealthPredisposition(),
    ),
  ).withStoreState(
    StoreState(
      home: home == null ? null : own(home),
      items: owned.map(own).toList(),
    ),
  );
}

List<String> storeLogsOf(LifeState state) => state.logs
    .where((GameLog log) => log.category == LogCategory.store)
    .map((GameLog log) => log.message)
    .toList();

List<String> ownedIdsOf(LifeState state) => [
  ?state.storeState.home?.itemId,
  ...state.storeState.items.map((OwnedStoreItem owned) => owned.itemId),
];
