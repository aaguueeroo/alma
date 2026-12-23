import 'package:alma/app/utils/number_format.dart';
import 'package:alma/core/engine/money_formatter.dart';
import 'package:alma/core/engine/store/store_block.dart';
import 'package:alma/core/engine/store/store_block_reason.dart';
import 'package:alma/core/models/store/life_stage.dart';
import 'package:alma/core/models/store/store_catalogue.dart';
import 'package:alma/core/models/store/store_effect.dart';
import 'package:alma/core/models/store/store_effect_type.dart';
import 'package:alma/core/models/store/store_holdings.dart';
import 'package:alma/core/models/store/store_item.dart';
import 'package:alma/core/models/store/store_item_kind.dart';
import 'package:alma/core/models/store/store_shelf.dart';
import 'package:alma/l10n/app_localizations.dart';

/// Turns the store's items, effects and rules into the texts the player reads.
class StoreTexts {
  const StoreTexts({
    required this.l10n,
    required this.catalogue,
    required this.money,
    required this.holdings,
    required this.age,
  });

  final AppLocalizations l10n;
  final StoreCatalogue catalogue;
  final MoneyFormatter money;
  final StoreHoldings holdings;
  final int age;

  String shelf(StoreShelf shelf) => switch (shelf) {
    StoreShelf.home => l10n.storeShelfHome,
    StoreShelf.work => l10n.storeShelfWork,
    StoreShelf.study => l10n.storeShelfStudy,
    StoreShelf.health => l10n.storeShelfHealth,
  };

  String kind(StoreItem item) => switch (item.kind) {
    StoreItemKind.rentedHome => l10n.storeKindRentedHome,
    StoreItemKind.ownedHome => l10n.storeKindOwnedHome,
    StoreItemKind.membership => l10n.storeKindMembership,
    StoreItemKind.object =>
      item.isHomeObject ? l10n.storeKindHomeObject : l10n.storeKindObject,
  };

  /// The price or, for what has none, the yearly cost.
  String cost(StoreItem item) => item.price > 0 || item.yearlyCost == 0
      ? money.format(item.price)
      : yearlyCost(item);

  String yearlyCost(StoreItem item) =>
      l10n.storeAmountPerYear(money.format(item.yearlyCost));

  String yearlyCostLabel(StoreItem item) => switch (item.kind) {
    StoreItemKind.rentedHome => l10n.storeRentLabel,
    StoreItemKind.ownedHome => l10n.storeUpkeepLabel,
    StoreItemKind.object ||
    StoreItemKind.membership => l10n.storeYearlyCostLabel,
  };

  String effect(StoreEffect effect) {
    if (effect.isExpiredAt(age)) {
      return l10n.storeEffectExpired(effect.untilAge!);
    }
    final String signed = formatSignedNumber(effect.value);
    final int count = effect.value.round();
    final String text = switch (effect.type) {
      StoreEffectType.workPerformance => l10n.storeEffectWork(signed),
      StoreEffectType.studyPerformance => l10n.storeEffectStudy(signed),
      StoreEffectType.freeDays => l10n.storeEffectFreeDays(count),
      StoreEffectType.physical => l10n.storeEffectPhysical(signed),
      StoreEffectType.mental => l10n.storeEffectMental(signed),
      StoreEffectType.stress => l10n.storeEffectStress(signed),
      StoreEffectType.slowerDecline => l10n.storeEffectSlowerDecline(count),
    };
    final int? untilAge = effect.untilAge;
    return untilAge == null ? text : l10n.storeEffectUntilAge(text, untilAge);
  }

  /// All the effects of an item in one text. Empty when it has none.
  String effects(StoreItem item) => item.effects.map(effect).join(' • ');

  String homeKindNeeded(StoreItem item) =>
      l10n.storeNeedsHomeKind(catalogue.homeKindName(item.requiredHomeKind!));

  /// Why [item] can't be bought.
  String block(StoreItem item, StoreBlock block) {
    final String missing = money.format(block.missingMoney);
    return switch (block.reason) {
      StoreBlockReason.owned => l10n.storeOwned,
      StoreBlockReason.livingHere => l10n.storeYourHome,
      StoreBlockReason.membershipActive => l10n.storeMembershipActive,
      StoreBlockReason.lifeStage => _unlocks(item.unlock.lifeStage),
      StoreBlockReason.homeKind => homeKindNeeded(item),
      StoreBlockReason.homeWithSpaces => l10n.storeNeedsHomeSpaces(
        item.spacesNeeded,
      ),
      StoreBlockReason.moreSpaces => l10n.storeNeedsMoreSpaces(
        item.spacesNeeded,
        block.freeSpaces,
      ),
      StoreBlockReason.money => l10n.storeNeedsMoney(missing),
      StoreBlockReason.moneyAfterSale => l10n.storeNeedsMoneyAfterSale(
        missing,
        holdings.home!.item.nameInSentence,
      ),
      StoreBlockReason.moneyFirstYear => l10n.storeNeedsMoneyFirstYear(missing),
    };
  }

  /// "home gym, garden and study room".
  String list(List<String> names) {
    if (names.length < 2) return names.join();
    final String first = names
        .take(names.length - 1)
        .reduce((String a, String b) => l10n.storeListMore(a, b));
    return l10n.storeListPair(first, names.last);
  }

  String _unlocks(LifeStage stage) => switch (stage) {
    LifeStage.child => l10n.storeItemLocked,
    LifeStage.teenager => l10n.storeUnlocksTeenager,
    LifeStage.adult => l10n.storeUnlocksAdult,
    LifeStage.senior => l10n.storeUnlocksSenior,
  };
}
