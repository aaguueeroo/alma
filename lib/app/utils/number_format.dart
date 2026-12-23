/// The minus sign used in the game's texts, instead of a hyphen.
const String kMinusSign = '−';

/// A number with its sign and no trailing zeros: "+0.5", "−2".
String formatSignedNumber(double value) {
  final String digits = value.abs().toStringAsFixed(2);
  final String trimmed = digits.replaceFirst(RegExp(r'\.?0+$'), '');
  return '${value < 0 ? kMinusSign : '+'}$trimmed';
}

/// A whole number with its thousands separated: "18,000".
String formatGrouped(int value) {
  final String digits = value.abs().toString().replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+$)'),
    (_) => ',',
  );
  return '${value < 0 ? kMinusSign : ''}$digits';
}
