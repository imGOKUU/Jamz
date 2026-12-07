import 'package:flutter/services.dart';

/// Currencies the user can pick, with display + number formatting.
class AppCurrency {
  const AppCurrency({
    required this.code,
    required this.name,
    required this.symbol,
    this.indianGrouping = false,
  });

  final String code;
  final String name;
  final String symbol;

  /// 1,00,000 (lakh) grouping instead of 100,000.
  final bool indianGrouping;

  static const AppCurrency inr = AppCurrency(
    code: 'INR',
    name: 'Indian Rupee',
    symbol: '₹',
    indianGrouping: true,
  );
  static const AppCurrency usd =
      AppCurrency(code: 'USD', name: 'US Dollar', symbol: r'$');
  static const AppCurrency eur =
      AppCurrency(code: 'EUR', name: 'Euro', symbol: '€');
  static const AppCurrency gbp =
      AppCurrency(code: 'GBP', name: 'British Pound', symbol: '£');

  static const List<AppCurrency> all = [inr, usd, eur, gbp];

  /// "₹ Indian Rupee (INR)"
  String get label => '$symbol $name ($code)';

  /// Formats [amount] with thousands separators, without the symbol.
  String format(int amount) {
    final String digits = amount.toString();
    if (digits.length <= 3) return digits;

    final String lastThree = digits.substring(digits.length - 3);
    final String rest = digits.substring(0, digits.length - 3);
    final int groupSize = indianGrouping ? 2 : 3;

    final List<String> groups = [];
    for (int end = rest.length; end > 0; end -= groupSize) {
      final int start = end - groupSize < 0 ? 0 : end - groupSize;
      groups.insert(0, rest.substring(start, end));
    }
    return '${groups.join(',')},$lastThree';
  }

  /// "₹30,000"
  String formatWithSymbol(int amount) => '$symbol${format(amount)}';

  /// Reads a formatted string back to a number (0 when empty).
  static int parse(String text) =>
      int.tryParse(text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
}

/// Keeps only digits and re-inserts separators as the user types.
class AmountInputFormatter extends TextInputFormatter {
  AmountInputFormatter(this.currency, {this.maxDigits = 12});

  final AppCurrency currency;
  final int maxDigits;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    String digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return const TextEditingValue();
    if (digits.length > maxDigits) return oldValue;
    digits = digits.replaceFirst(RegExp(r'^0+(?=\d)'), '');

    final String formatted = currency.format(int.parse(digits));
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
