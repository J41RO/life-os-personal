import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:life_os_finance/core/error/failures.dart';
import 'package:life_os_finance/domain/entities/user_profile.dart';
import 'package:life_os_finance/domain/repositories/i_user_repository.dart';
import 'package:life_os_finance/presentation/bloc/auth/auth_bloc.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'auth_bloc_test.mocks.dart';

@GenerateMocks([IUserRepository])
void main() {
  late AuthBloc authBloc;
  late MockIUserRepository mockUserRepository;

  setUp(() {
    mockUserRepository = MockIUserRepository();

    // Stub BEFORE building Bloc
    when(
      mockUserRepository.seedDefaultCategories(any),
    ).thenAnswer((_) async => const Right<Failure, void>(null));

    authBloc = AuthBloc(repository: mockUserRepository);
  });

  tearDown(() {
    authBloc.close();
  });

  final tUserIncomplete = UserProfile(
    id: '1',
    name: 'Test',
    email: 'test@gmail.com',
    currency: 'USD',
    privacyLevel: PrivacyLevel.private,
    isFounder: true,
    birthDate: null,
  );

  final tUserComplete = tUserIncomplete.copyWith(
    birthDate: DateTime(2000, 1, 1),
  );

  group('AuthCheckRequested', () {
    blocTest<AuthBloc, AuthState>(
      'emits [AuthLocked] when User exists and is complete',
      build: () {
        when(
          mockUserRepository.getUser(),
        ).thenAnswer((_) async => Right(tUserComplete));
        when(mockUserRepository.hasPin('1')).thenAnswer((_) async => true);
        when(mockUserRepository.getPinLength('1')).thenAnswer((_) async => 4);
        return authBloc;
      },
      act: (bloc) => bloc.add(AuthCheckRequested()),
      expect: () => [AuthLocked(tUserComplete, pinLength: 4)],
    );

    blocTest<AuthBloc, AuthState>(
      'emits [AuthOnboardingRequired] when User exists but is incomplete',
      build: () {
        when(
          mockUserRepository.getUser(),
        ).thenAnswer((_) async => Right(tUserIncomplete));
        when(mockUserRepository.hasPin('1')).thenAnswer((_) async => false);
        return authBloc;
      },
      act: (bloc) => bloc.add(AuthCheckRequested()),
      expect: () => [AuthOnboardingRequired(tUserIncomplete)],
    );

    blocTest<AuthBloc, AuthState>(
      'emits [Unauthenticated] when User does not exist (CacheFailure)',
      build: () {
        when(
          mockUserRepository.getUser(),
        ).thenAnswer((_) async => Left(CacheFailure()));
        return authBloc;
      },
      act: (bloc) => bloc.add(AuthCheckRequested()),
      expect: () => [Unauthenticated()],
    );
  });

  group('AuthLoginRequested (Google)', () {
    blocTest<AuthBloc, AuthState>(
      'emits [AuthLoading, AuthOnboardingRequired] when login succeeds (New User)',
      build: () {
        when(
          mockUserRepository.signInAndRegisterFounder(),
        ).thenAnswer((_) async => Right(tUserIncomplete));
        when(mockUserRepository.hasPin('1')).thenAnswer((_) async => false);
        return authBloc;
      },
      act: (bloc) => bloc.add(AuthLoginRequested()),
      expect: () => [AuthLoading(), AuthOnboardingRequired(tUserIncomplete)],
    );

    blocTest<AuthBloc, AuthState>(
      'emits [AuthLoading, AuthLocked] when login succeeds (Existing Complete User)',
      build: () {
        when(
          mockUserRepository.signInAndRegisterFounder(),
        ).thenAnswer((_) async => Right(tUserComplete));
        when(mockUserRepository.hasPin('1')).thenAnswer((_) async => true);
        when(mockUserRepository.getPinLength('1')).thenAnswer((_) async => 4);
        return authBloc;
      },
      act: (bloc) => bloc.add(AuthLoginRequested()),
      expect: () => [AuthLoading(), AuthLocked(tUserComplete, pinLength: 4)],
    );
  });

  group('AuthUnlockRequested', () {
    blocTest<AuthBloc, AuthState>(
      'emits [Authenticated] when PIN is correct',
      build: () {
        when(
          mockUserRepository.verifyPin('1', '1234'),
        ).thenAnswer((_) async => const Right(true));
        when(
          mockUserRepository.getInactivityTimeout(),
        ).thenAnswer((_) async => 5);
        return authBloc;
      },
      seed: () => AuthLocked(tUserComplete, pinLength: 4),
      act: (bloc) => bloc.add(const AuthUnlockRequested('1234')),
      expect: () => [Authenticated(tUserComplete)],
    );

    blocTest<AuthBloc, AuthState>(
      'emits [AuthError, AuthLocked] when PIN is incorrect',
      build: () {
        when(
          mockUserRepository.verifyPin('1', 'wrong'),
        ).thenAnswer((_) async => const Right(false));
        return authBloc;
      },
      seed: () => AuthLocked(tUserComplete, pinLength: 4),
      act: (bloc) => bloc.add(const AuthUnlockRequested('wrong')),
      expect: () => [
        const AuthError('PIN incorrecto'),
        AuthLocked(tUserComplete, pinLength: 4),
      ],
    );
  });

  group('AuthLockRequested', () {
    blocTest<AuthBloc, AuthState>(
      'emits [AuthLocked] when current state is Authenticated',
      build: () {
        when(mockUserRepository.getPinLength('1')).thenAnswer((_) async => 4);
        return authBloc;
      },
      seed: () => Authenticated(tUserComplete),
      act: (bloc) => bloc.add(AuthLockRequested()),
      expect: () => [AuthLocked(tUserComplete, pinLength: 4)],
    );
  });
}
