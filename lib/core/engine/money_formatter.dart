import 'package:alma/app/utils/number_format.dart';

const String kDefaultCurrencySymbol = r'$';

/// Writes amounts with the currency symbol of the life being played.
class MoneyFormatter {
  String _symbol = kDefaultCurrencySymbol;

  void loadSymbol(String symbol) => _symbol = symbol;

  /// The store's format, with thousands separated: "$18,000".
  String format(int amount) => amount < 0
      ? '$kMinusSign$_symbol${formatGrouped(-amount)}'
      : '$_symbol${formatGrouped(amount)}';

  /// The format of the life screen, the jobs and the work log: "$18000".
  String formatPlain(int amount) => '$_symbol$amount';
}
