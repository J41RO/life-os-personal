import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:life_os_finance/core/usecases/usecase.dart';
import 'package:life_os_finance/domain/entities/user_profile.dart';
import 'package:life_os_finance/domain/repositories/i_user_repository.dart';
import 'package:life_os_finance/domain/usecases/get_user_profile.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'get_user_profile_test.mocks.dart';

@GenerateMocks([IUserRepository])
void main() {
  late GetUserProfile usecase;
  late MockIUserRepository mockUserRepository;

  setUp(() {
    mockUserRepository = MockIUserRepository();
    usecase = GetUserProfile(mockUserRepository);
  });

  const tUserProfile = UserProfile(
    id: '1',
    name: 'Test User',
    currency: 'USD',
    privacyLevel: PrivacyLevel.private,
  );

  test('should get user profile from the repository', () async {
    // arrange
    when(
      mockUserRepository.getUser(),
    ).thenAnswer((_) async => const Right(tUserProfile));
    // act
    final result = await usecase(NoParams());
    // assert
    expect(result, const Right(tUserProfile));
    verify(mockUserRepository.getUser());
    verifyNoMoreInteractions(mockUserRepository);
  });
}
