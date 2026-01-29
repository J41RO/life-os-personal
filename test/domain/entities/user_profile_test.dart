import 'package:flutter_test/flutter_test.dart';
import 'package:life_os_finance/domain/entities/user_profile.dart';

void main() {
  group('UserProfile', () {
    const tId = '123';
    const tGoogleId = 'google_123';
    const tName = 'John Doe';
    const tEmail = 'john@example.com';
    final tBirthDate = DateTime(1990, 1, 1);
    const tCurrency = 'USD';
    const tPrivacyLevel = PrivacyLevel.private;

    test('should supports value comparison with new fields', () async {
      // assert
      final userProfile = UserProfile(
        id: tId,
        googleId: tGoogleId,
        name: tName,
        email: tEmail,
        birthDate: tBirthDate,
        currency: tCurrency,
        privacyLevel: tPrivacyLevel,
      );

      expect(userProfile.props, [
        tId,
        tGoogleId,
        tName,
        tEmail,
        tBirthDate,
        tCurrency,
        tPrivacyLevel,
        false, // isFounder default
      ]);
    });
  });
}
