import 'package:flutter/material.dart';
import 'package:alma/app/constants/spacing.dart';
import 'package:alma/ui/life/store/store_confirmation.dart';

/// Asks before anything is bought or let go. The title scrolls with the text
/// and the buttons stay outside, so large text can never hide them.
class StoreConfirmDialogWidget extends StatefulWidget {
  const StoreConfirmDialogWidget({super.key, required this.confirmation});

  final StoreConfirmation confirmation;

  static Future<bool> show(
    BuildContext context,
    StoreConfirmation confirmation,
  ) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => StoreConfirmDialogWidget(confirmation: confirmation),
    );
    return confirmed ?? false;
  }

  @override
  State<StoreConfirmDialogWidget> createState() =>
      _StoreConfirmDialogWidgetState();
}

class _StoreConfirmDialogWidgetState extends State<StoreConfirmDialogWidget> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final StoreConfirmation confirmation = widget.confirmation;
    return AlertDialog(
      semanticLabel: confirmation.title,
      content: Scrollbar(
        controller: _scrollController,
        thumbVisibility: true,
        child: SingleChildScrollView(
          controller: _scrollController,
          padding: const EdgeInsets.only(right: kSpacing12),
          child: _buildContent(theme, confirmation),
        ),
      ),
      actionsOverflowDirection: VerticalDirection.up,
      actionsOverflowButtonSpacing: kSpacing8,
      actions: [
        TextButton(
          onPressed: () => _close(false),
          child: Text(confirmation.dismissLabel),
        ),
        TextButton(
          style: TextButton.styleFrom(
            foregroundColor: theme.colorScheme.secondary,
            textStyle: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          onPressed: () => _close(true),
          child: Text(confirmation.confirmLabel),
        ),
      ],
    );
  }

  Widget _buildContent(ThemeData theme, StoreConfirmation confirmation) {
    final String? soldHeader = confirmation.soldHeader;
    final String? keptMessage = confirmation.keptMessage;
    final String? total = confirmation.total;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          header: true,
          child: Text(confirmation.title, style: theme.textTheme.titleLarge),
        ),
        for (final String message in confirmation.messages) ...[
          kVerticalGap12,
          Text(message),
        ],
        if (confirmation.soldRows.isNotEmpty) ...[
          if (soldHeader != null) ...[kVerticalGap12, Text(soldHeader)],
          for (final String row in confirmation.soldRows) ...[
            kVerticalGap8,
            _BulletRow(text: row),
          ],
        ],
        if (keptMessage != null) ...[kVerticalGap12, Text(keptMessage)],
        if (total != null) ...[
          kVerticalGap16,
          Text(total, style: theme.textTheme.titleMedium),
        ],
      ],
    );
  }

  /// Answers once: a second quick tap finds the dialog already closing.
  void _close(bool confirmed) {
    if (ModalRoute.of(context)?.isCurrent ?? false) {
      Navigator.of(context).pop(confirmed);
    }
  }
}

class _BulletRow extends StatelessWidget {
  const _BulletRow({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: kSpacing8),
          child: Icon(
            Icons.circle,
            size: kSpacing4,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        kHorizontalGap12,
        Expanded(child: Text(text)),
      ],
    );
  }
}
