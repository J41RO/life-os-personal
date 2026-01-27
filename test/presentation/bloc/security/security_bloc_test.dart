import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:personal_finance/core/errors/failures.dart';
import 'package:personal_finance/domain/repositories/security_repository.dart';
import 'package:personal_finance/presentation/bloc/security/security_bloc.dart';
import 'package:personal_finance/presentation/bloc/security/security_event.dart';
import 'package:personal_finance/presentation/bloc/security/security_state.dart';

import 'security_bloc_test.mocks.dart';

@GenerateMocks([SecurityRepository])
void main() {
  late SecurityBloc bloc;
  late MockSecurityRepository mockSecurityRepository;

  setUp(() {
    mockSecurityRepository = MockSecurityRepository();
    bloc = SecurityBloc(securityRepository: mockSecurityRepository);
  });

  tearDown(() {
    bloc.close();
  });

  test('initial state should be SecurityInitial', () {
    expect(bloc.state, equals(SecurityInitial()));
  });

  group('CheckAuthStatus', () {
    test('should emit [SecurityLoading, SecurityLocked] when PIN is set',
        () async {
      // arrange
      when(mockSecurityRepository.isPinSet())
          .thenAnswer((_) async => const Right(true));

      // assert later
      final expected = [
        SecurityLoading(),
        const SecurityLocked(),
      ];
      expectLater(bloc.stream, emitsInOrder(expected));

      // act
      bloc.add(const CheckAuthStatus());
    });

    test(
        'should emit [SecurityLoading, SecurityUnauthenticated] when PIN is NOT set',
        () async {
      // arrange
      when(mockSecurityRepository.isPinSet())
          .thenAnswer((_) async => const Right(false));

      // assert later
      final expected = [
        SecurityLoading(),
        SecurityUnauthenticated(),
      ];
      expectLater(bloc.stream, emitsInOrder(expected));

      // act
      bloc.add(const CheckAuthStatus());
    });

    test('should emit [SecurityLoading, SecurityError] when error occurs',
        () async {
      // arrange
      when(mockSecurityRepository.isPinSet())
          .thenAnswer((_) async => const Left(CacheFailure('Error')));

      // assert later
      final expected = [
        SecurityLoading(),
        const SecurityError('Error checking security status'),
      ];
      expectLater(bloc.stream, emitsInOrder(expected));

      // act
      bloc.add(const CheckAuthStatus());
    });
  });

  group('SetPin', () {
    const tPin = '1234';

    test('should emit [SecurityLoading, SecurityAuthenticated] when success',
        () async {
      // arrange
      when(mockSecurityRepository.setPin(tPin))
          .thenAnswer((_) async => const Right(null));

      // assert later
      final expected = [
        SecurityLoading(),
        SecurityAuthenticated(),
      ];
      expectLater(bloc.stream, emitsInOrder(expected));

      // act
      bloc.add(const SetPin(tPin));
    });

    test('should emit [SecurityLoading, SecurityError] when failure', () async {
      // arrange
      when(mockSecurityRepository.setPin(tPin))
          .thenAnswer((_) async => const Left(CacheFailure('Error')));

      // assert later
      final expected = [
        SecurityLoading(),
        const SecurityError('Failed to set PIN'),
      ];
      expectLater(bloc.stream, emitsInOrder(expected));

      // act
      bloc.add(const SetPin(tPin));
    });
  });

  group('VerifyPin', () {
    const tPin = '1234';

    test('should emit [SecurityAuthenticated] when PIN matches', () async {
      // arrange
      when(mockSecurityRepository.verifyPin(tPin))
          .thenAnswer((_) async => const Right(true));

      // assert later
      expectLater(
        bloc.stream,
        emitsInOrder([SecurityAuthenticated()]),
      );

      // act
      bloc.add(const VerifyPin(tPin));
    });

    test(
        'should emit [SecurityLocked(isPinError: true)] when PIN does NOT match',
        () async {
      // arrange
      when(mockSecurityRepository.verifyPin(tPin))
          .thenAnswer((_) async => const Right(false));

      // assert later
      expectLater(
        bloc.stream,
        emitsInOrder([const SecurityLocked(isPinError: true)]),
      );

      // act
      bloc.add(const VerifyPin(tPin));
    });
  });

  group('AuthenticateBiometrics', () {
    test('should emit [SecurityAuthenticated] when biometric success',
        () async {
      // arrange
      when(mockSecurityRepository.authenticateWithBiometrics())
          .thenAnswer((_) async => const Right(true));

      // assert later
      expectLater(
        bloc.stream,
        emitsInOrder([SecurityAuthenticated()]),
      );

      // act
      bloc.add(const AuthenticateBiometrics());
    });

    test('should emit [SecurityLocked] when biometric fails or cancelled',
        () async {
      // arrange
      when(mockSecurityRepository.authenticateWithBiometrics())
          .thenAnswer((_) async => const Right(false));

      // assert later
      expectLater(
        bloc.stream,
        emitsInOrder([const SecurityLocked(isPinError: false)]),
      );

      // act
      bloc.add(const AuthenticateBiometrics());
    });
  });

  group('LogOut', () {
    test('should emit [SecurityLocked]', () async {
      // assert later
      expectLater(bloc.stream, emits(isA<SecurityLocked>()));

      // act
      bloc.add(const LogOut());
    });
  });
}
