import 'package:alma/app/utils/number_format.dart';

const String kDefaultCurrencySymbol = r'$';

/// Writes amounts with the currency symbol of the life being played.
class MoneyFormatter {
  String _symbol = kDefaultCurrencySymbol;

  void loadSymbol(String symbol) => _symbol = symbol;

  /// The symbol and the amount with its thousands separated: "$18,000".
  String format(int amount) => amount < 0
      ? '$kMinusSign$_symbol${formatGrouped(-amount)}'
      : '$_symbol${formatGrouped(amount)}';
}
