import 'package:intl/intl.dart';

/// Utility class for formatting currency amounts.
class CurrencyFormatter {
  /// Formats the amount based on the currency code.
  ///
  /// [currency] - The currency code (e.g., 'COP', 'USD').
  /// [amount] - The numeric amount to format.
  ///
  /// Rules:
  /// - USD: 1,000.00 (en_US)
  /// - COP/Others: 1.000,00 (es_CO) - Following LATAM convention
  static String format(double amount, {String currency = 'COP'}) {
    final code = currency.toUpperCase();
    String locale;
    int decimalDigits;

    if (code == 'USD') {
      locale = 'en_US';
      decimalDigits = 2;
    } else {
      // Default to Colombia/LATAM for COP and others
      locale = 'es_CO';
      decimalDigits = 2; // User requested decimals
    }

    final formatter = NumberFormat.currency(
      locale: locale,
      symbol: '', // We handle symbol separately or let the UI add it
      decimalDigits: decimalDigits,
    );

    return formatter.format(amount).trim();
  }
}
