import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Goes back from a screen of the store when the store is closed. It waits for
/// the screen to be on top, so it never closes something else over it.
class StoreExitWidget extends StatefulWidget {
  const StoreExitWidget({
    super.key,
    required this.isClosed,
    required this.child,
  });

  final bool isClosed;
  final Widget child;

  @override
  State<StoreExitWidget> createState() => _StoreExitWidgetState();
}

class _StoreExitWidgetState extends State<StoreExitWidget> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Also subscribes to the route, to be told when it gets to the top.
    _leaveIfClosed(isOnTop: ModalRoute.isCurrentOf(context) ?? false);
  }

  @override
  void didUpdateWidget(StoreExitWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.isClosed) {
      _leaveIfClosed(isOnTop: ModalRoute.isCurrentOf(context) ?? false);
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;

  void _leaveIfClosed({required bool isOnTop}) {
    if (!widget.isClosed || !isOnTop) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
      if (context.canPop()) context.pop();
    });
  }
}
