/// How large the player wants the game's text. [scale] multiplies every font size.
enum TextSize {
  small(0.9),
  normal(1.0),
  large(1.2);

  const TextSize(this.scale);

  final double scale;
}
