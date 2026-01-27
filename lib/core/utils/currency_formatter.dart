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
  static String? _globalLocale;

  /// Sets a global locale to be used by default (e.g., from user settings).
  static void setGlobalLocale(String? locale) {
    _globalLocale = locale;
  }

  static String format(double amount,
      {String currency = 'COP', String? locale}) {
    final code = currency.toUpperCase();
    String effectiveLocale;
    int decimalDigits;

    if (locale != null) {
      effectiveLocale = locale;
      decimalDigits = 2;
    } else if (_globalLocale != null) {
      effectiveLocale = _globalLocale!;
      decimalDigits = 2;
    } else if (code == 'USD') {
      effectiveLocale = 'en_US';
      decimalDigits = 2;
    } else {
      // Default to Colombia/LATAM for COP and others
      effectiveLocale = 'es_CO';
      decimalDigits = 2; // User requested decimals
    }

    final formatter = NumberFormat.currency(
      locale: effectiveLocale,
      symbol: '', // We handle symbol separately or let the UI add it
      decimalDigits: decimalDigits,
    );

    return formatter.format(amount).trim();
  }

  /// Parses a formatted currency string back to a double.
  /// Handles both comma and point decimal separators based on the likely locale
  /// or simply attempts to clean non-numeric characters.
  static double parse(String value) {
    if (value.isEmpty) return 0.0;

    // Remove all characters except digits, dots, and commas
    String clean = value.replaceAll(RegExp(r'[^\d.,-]'), '');

    // Heuristic: If it has both dot and comma, assume the last one is the decimal
    // If it has only one, check global locale or simply standard logic
    if (clean.contains(',') && clean.contains('.')) {
      if (clean.lastIndexOf(',') > clean.lastIndexOf('.')) {
        // e.g. 1.000,00 (European/LATAM) -> replace dots, replace comma with dot
        clean = clean.replaceAll('.', '').replaceAll(',', '.');
      } else {
        // e.g. 1,000.00 (US) -> replace commas
        clean = clean.replaceAll(',', '');
      }
    } else if (clean.contains(',')) {
      // If only comma: depends on locale, but standard in Dart double.parse is dot.
      // If user typed "10,50", usually means decimal in LATAM.
      // If "1,000", could be thousand separator.
      // Simplest robust strategy for manual input:
      // If comma is used, replace with dot IF there are no other dots?
      // Or check if index is near end?

      // Let's rely on the _globalLocale if set
      if (_globalLocale == 'es_CO' || _globalLocale == 'es_ES') {
        // Comma is decimal
        clean = clean.replaceAll('.', '').replaceAll(',', '.');
      } else {
        // Comma is likely thousands separator in default US/System, BUT
        // if user manually typed "200,00" meant as decimal...
        // Let's try to be smart: if more than 3 digits after comma, it's thousand separator.
        // If 2 or 1, it's decimal.
        final parts = clean.split(',');
        if (parts.length > 1 && parts.last.length <= 2) {
          clean = clean.replaceAll(',', '.');
        } else {
          clean = clean.replaceAll(',', '');
        }
      }
    }

    return double.tryParse(clean) ?? 0.0;
  }
}
