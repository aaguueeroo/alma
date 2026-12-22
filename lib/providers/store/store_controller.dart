import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:alma/core/engine/store/store_action_result.dart';
import 'package:alma/core/engine/store/store_engine.dart';
import 'package:alma/core/models/life.dart';
import 'package:alma/core/models/store/store_item.dart';
import 'package:alma/providers/game/game_state_provider.dart';
import 'package:alma/providers/life/life_controller.dart';
import 'package:alma/providers/store/store_loader.dart';

/// What the player does in the store of the current life.
class StoreController {
  const StoreController(this._ref);

  final Ref _ref;

  StoreEngine get _engine => _ref.read(storeEngineProvider);

  Life? get _life => _ref.read(lifeControllerProvider).currentLife;

  /// Returns the message to show, or null when nothing was bought.
  String? buy(StoreItem item) =>
      _change((LifeState state) => _engine.buy(state, item));

  /// Sells, cancels or leaves. Returns the message to show, or null when
  /// nothing changed.
  String? letGo(StoreItem item) =>
      _change((LifeState state) => _engine.letGo(state, item.id));

  Future<void> retryLoading() async {
    final Life? life = _life;
    if (life == null) return;
    await _ref.read(storeLoaderProvider.notifier).load(life.templateId);
  }

  String? _change(StoreActionResult? Function(LifeState state) action) {
    final Life? life = _life;
    if (life == null) return null;
    final StoreActionResult? result = action(life.state);
    if (result == null) return null;
    _ref.read(lifeControllerProvider.notifier).updateLifeState(result.state);
    return result.message;
  }
}

final storeControllerProvider = Provider<StoreController>(
  (ref) => StoreController(ref),
);
