import 'package:intl/intl.dart';

/// Centralized currency and number formatting utilities.
class CurrencyFormatter {
  static final _inrFormat = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 2,
  );

  static final _compactInrFormat = NumberFormat.compactCurrency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 2,
  );

  static final _percentFormat = NumberFormat('+0.00;-0.00');

  /// Formats a double value as ₹X,XX,XXX.XX
  static String formatINR(double value) => _inrFormat.format(value);

  /// Formats paise (int) as ₹X,XX,XXX.XX
  static String formatPaise(int paise) => _inrFormat.format(paise / 100.0);

  /// Compact format for large values (e.g., ₹1.5L)
  static String formatCompactINR(double value) =>
      _compactInrFormat.format(value);

  /// Formats a percentage with sign: +2.45 or -1.30
  static String formatPercent(double value) =>
      '${_percentFormat.format(value)}%';

  /// Formats a change value with sign: +₹125.50 or -₹42.00
  static String formatChange(double value) {
    final sign = value >= 0 ? '+' : '';
    return '$sign${_inrFormat.format(value)}';
  }
}
