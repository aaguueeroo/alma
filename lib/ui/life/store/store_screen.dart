import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:alma/app/constants/spacing.dart';
import 'package:alma/core/models/store/store_item.dart';
import 'package:alma/core/models/store/store_shelf.dart';
import 'package:alma/l10n/app_localizations.dart';
import 'package:alma/ui/debug/widgets/debug_app_bar_button.dart';
import 'package:alma/ui/life/store/store_view.dart';
import 'package:alma/ui/life/store/widgets/store_item_tile_widget.dart';
import 'package:alma/ui/life/store/widgets/store_message_host_widget.dart';
import 'package:alma/ui/life/store/widgets/store_page_widget.dart';
import 'package:alma/ui/life/store/widgets/store_shelf_chips_widget.dart';
import 'package:alma/ui/shared/empty_message_widget.dart';

/// The shelves of the store.
class StoreScreen extends StatefulWidget {
  const StoreScreen({super.key});

  @override
  State<StoreScreen> createState() => _StoreScreenState();
}

class _StoreScreenState extends State<StoreScreen> {
  /// Null until the player chooses one.
  StoreShelf? _chosenShelf;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    return StorePageWidget(
      title: l10n.store,
      isStoreEntrance: true,
      actions: const [
        DebugAppBarButton(navigationContext: DebugNavigationContext.mainMenu),
      ],
      buildBody: _buildShelves,
      buildBottomBar: (BuildContext context, StoreView view) => OutlinedButton(
        onPressed: () => context.push('/life/store/my-things'),
        child: Text(l10n.storeMyThings),
      ),
    );
  }

  Widget _buildShelves(BuildContext context, StoreView view) {
    final StoreShelf shelf =
        _chosenShelf ?? view.catalogue.openingShelf(view.life.age);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        StoreShelfChipsWidget(
          selected: shelf,
          texts: view.texts,
          onChanged: (StoreShelf shelf) => setState(() => _chosenShelf = shelf),
        ),
        Expanded(child: _buildItems(view, shelf)),
      ],
    );
  }

  Widget _buildItems(StoreView view, StoreShelf shelf) {
    final List<StoreItem> items = view.catalogue.itemsOnShelf(shelf);
    if (items.isEmpty) {
      return SingleChildScrollView(
        padding: kPaddingScreen,
        child: EmptyMessageWidget(message: view.texts.l10n.storeShelfEmpty),
      );
    }
    return ListView.separated(
      // A list of its own for each shelf, so every shelf starts at the top.
      key: ValueKey<StoreShelf>(shelf),
      padding: kPaddingScreen,
      itemCount: items.length,
      separatorBuilder: (_, _) => kVerticalGap8,
      itemBuilder: (BuildContext context, int index) {
        final StoreItem item = items[index];
        return StoreItemTileWidget(
          item: item,
          block: view.engine.blockFor(view.life, item),
          texts: view.texts,
          onTap: () => _openItem(context, item),
        );
      },
    );
  }

  /// An item that is bought comes back with the message about it.
  Future<void> _openItem(BuildContext context, StoreItem item) async {
    final String? message = await context.push<String>(
      '/life/store/item/${item.id}',
    );
    if (message != null && context.mounted) {
      StoreMessageHostWidget.show(context, message);
    }
  }
}
