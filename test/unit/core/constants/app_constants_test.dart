import 'package:flutter_test/flutter_test.dart';
import 'package:personal_finance/core/constants/app_constants.dart';

void main() {
  group('AppConstants', () {
    test('App name is defined and not empty', () {
      expect(AppConstants.appName, isNotEmpty);
      expect(AppConstants.appName, 'MisFinanzas Personal');
    });

    test('App version follows semantic versioning', () {
      expect(AppConstants.appVersion, isNotEmpty);
      expect(AppConstants.appVersion, matches(RegExp(r'^\d+\.\d+\.\d+$')));
    });

    test('Database constants are defined', () {
      expect(AppConstants.dbName, isNotEmpty);
      expect(AppConstants.dbName, 'personal_finance.db');
      expect(AppConstants.dbVersion, greaterThan(0));
      expect(AppConstants.dbVersion, 14);
    });

    test('Database folder name is defined', () {
      expect(AppConstants.dbFolder, isNotEmpty);
      expect(AppConstants.dbFolder, 'databases');
    });

    test('Backup folder name is defined', () {
      expect(AppConstants.backupFolder, isNotEmpty);
      expect(AppConstants.backupFolder, 'backups');
    });

    test('SharedPreferences keys are defined', () {
      expect(AppConstants.keyThemeMode, isNotEmpty);
      expect(AppConstants.keyOnboardingCompleted, isNotEmpty);
    });
  });
}
