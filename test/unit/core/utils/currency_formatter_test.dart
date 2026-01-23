import 'package:flutter_test/flutter_test.dart';
import 'package:personal_finance/core/utils/currency_formatter.dart';

void main() {
  group('CurrencyFormatter', () {
    test('formats USD with dots by default', () {
      final result = CurrencyFormatter.format(1234.56, currency: 'USD');
      // USD defaults to en_US: 1,234.56
      expect(result, contains('1,234.56'));
    });

    test('formats COP with commas by default', () {
      final result = CurrencyFormatter.format(1234.56, currency: 'COP');
      // COP defaults to es_CO: 1.234,56
      expect(result, contains('1.234,56'));
    });

    test('respects explicit locale argument en_US', () {
      // Force COP to look like US (dots)
      final result =
          CurrencyFormatter.format(1234.56, currency: 'COP', locale: 'en_US');
      expect(result, contains('1,234.56'));
    });

    test('respects explicit locale argument es_CO', () {
      // Force USD to look like LATAM (commas)
      final result =
          CurrencyFormatter.format(1234.56, currency: 'USD', locale: 'es_CO');
      expect(result, contains('1.234,56'));
    });

    test('global locale overrides default but can be reset', () {
      // 1. Set global to es_CO (commas)
      CurrencyFormatter.setGlobalLocale('es_CO');
      expect(CurrencyFormatter.format(1234.56, currency: 'USD'),
          contains('1.234,56'));

      // 2. Reset to null (should revert to default USD -> dots)
      CurrencyFormatter.setGlobalLocale(null);
      expect(CurrencyFormatter.format(1234.56, currency: 'USD'),
          contains('1,234.56'));
    });
  });
}
