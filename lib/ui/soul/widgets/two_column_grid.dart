import 'package:flutter/material.dart';
import 'package:alma/app/constants/spacing.dart';

/// Lays [children] out in rows of two equal columns. A row grows with its
/// content, so large text never overflows.
class TwoColumnGrid extends StatelessWidget {
  const TwoColumnGrid({super.key, required this.children});

  final List<Widget> children;

  static const double _spacing = kSpacing16;

  /// Width to height of a cell whose content fits.
  static const double _aspectRatio = 1.5;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double minHeight =
            (constraints.maxWidth - _spacing) / 2 / _aspectRatio;
        return Column(
          children: <Widget>[
            for (int i = 0; i < children.length; i += 2) ...<Widget>[
              if (i > 0) const SizedBox(height: _spacing),
              ConstrainedBox(
                constraints: BoxConstraints(minHeight: minHeight),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(child: children[i]),
                    const SizedBox(width: _spacing),
                    Expanded(
                      child: i + 1 < children.length
                          ? children[i + 1]
                          : const SizedBox.shrink(),
                    ),
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}
