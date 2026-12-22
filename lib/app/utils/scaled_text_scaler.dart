import 'package:flutter/painting.dart';

/// Multiplies the device's own text scaling by [factor], so the game's text
/// size adds to the system font size instead of replacing it.
class ScaledTextScaler extends TextScaler {
  const ScaledTextScaler({required this.base, required this.factor});

  final TextScaler base;
  final double factor;

  @override
  double scale(double fontSize) => base.scale(fontSize) * factor;

  @override
  double get textScaleFactor => scale(1);

  @override
  bool operator ==(Object other) =>
      other is ScaledTextScaler && other.base == base && other.factor == factor;

  @override
  int get hashCode => Object.hash(base, factor);
}
