import 'package:alma/core/engine/store/store_block_reason.dart';

/// The first reason an item can't be bought, with the numbers its text needs.
class StoreBlock {
  const StoreBlock(this.reason, {this.missingMoney = 0, this.freeSpaces = 0});

  final StoreBlockReason reason;
  final int missingMoney;
  final int freeSpaces;
}
