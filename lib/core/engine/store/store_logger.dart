import 'package:alma/core/engine/game_logger.dart';
import 'package:alma/core/models/enums/log_category.dart';
import 'package:alma/core/models/life.dart';

class StoreLogger {
  StoreLogger._();

  static LifeState log(LifeState state, String message) =>
      GameLogger.addLog(state, message: message, category: LogCategory.store);
}
