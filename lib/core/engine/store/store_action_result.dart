import 'package:alma/core/models/life.dart';

/// The life after buying or letting go of something, and the main log line it wrote.
class StoreActionResult {
  const StoreActionResult({required this.state, required this.message});

  final LifeState state;
  final String message;
}
