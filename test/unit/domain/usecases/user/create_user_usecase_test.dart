import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:personal_finance/core/errors/failures.dart';
import 'package:personal_finance/domain/entities/user_entity.dart';
import 'package:personal_finance/domain/repositories/user_repository.dart';
import 'package:personal_finance/domain/usecases/user/create_user_usecase.dart';

import 'create_user_usecase_test.mocks.dart';

@GenerateMocks([UserRepository])
void main() {
  late CreateUserUseCase useCase;
  late MockUserRepository mockRepository;

  setUp(() {
    mockRepository = MockUserRepository();
    useCase = CreateUserUseCase(mockRepository);
  });

  group('CreateUserUseCase', () {
    const fullName = 'Test User';
    final birthDate = DateTime(1990, 1, 1);
    const country = 'Colombia';
    const currency = 'COP';

    test('should create user successfully with valid data', () async {
      // Arrange
      when(mockRepository.getCurrentUser())
          .thenAnswer((_) async => const Right(null));
      when(mockRepository.createUser(any))
          .thenAnswer((_) async => Right(UserEntity(
                id: 1,
                fullName: fullName,
                birthDate: birthDate,
                country: country,
                currency: currency,
                createdAt: DateTime.now(),
                updatedAt: DateTime.now(),
              )));

      // Act
      final result = await useCase(
        fullName: fullName,
        birthDate: birthDate,
        country: country,
        currency: currency,
      );

      // Assert
      expect(result.isRight(), true);
      verify(mockRepository.getCurrentUser());
      verify(mockRepository.createUser(any));
    });

    test('should return ValidationFailure when name is empty', () async {
      // Act
      final result = await useCase(
        fullName: '',
        birthDate: birthDate,
        country: country,
        currency: currency,
      );

      // Assert
      expect(result.isLeft(), true);
      result.fold(
        (failure) {
          expect(failure, isA<ValidationFailure>());
          expect(
            (failure as ValidationFailure).message,
            'Full name cannot be empty',
          );
        },
        (_) => fail('Should return failure'),
      );
      verifyNever(mockRepository.createUser(any));
    });

    test('should return ValidationFailure when name is too short', () async {
      // Act
      final result = await useCase(
        fullName: 'A',
        birthDate: birthDate,
        country: country,
        currency: currency,
      );

      // Assert
      expect(result.isLeft(), true);
      result.fold(
        (failure) => expect(failure, isA<ValidationFailure>()),
        (_) => fail('Should return failure'),
      );
    });

    test('should return ValidationFailure when user is too young', () async {
      // Act
      final result = await useCase(
        fullName: fullName,
        birthDate: DateTime.now().subtract(const Duration(days: 365 * 10)),
        country: country,
        currency: currency,
      );

      // Assert
      expect(result.isLeft(), true);
      result.fold(
        (failure) {
          expect(failure, isA<ValidationFailure>());
          expect(
            (failure as ValidationFailure).message,
            contains('at least 13 years old'),
          );
        },
        (_) => fail('Should return failure'),
      );
    });

    test('should return ValidationFailure when birthDate is in future',
        () async {
      // Act
      final result = await useCase(
        fullName: fullName,
        birthDate: DateTime.now().add(const Duration(days: 1)),
        country: country,
        currency: currency,
      );

      // Assert
      expect(result.isLeft(), true);
      result.fold(
        (failure) => expect(failure, isA<ValidationFailure>()),
        (_) => fail('Should return failure'),
      );
    });

    test('should return ValidationFailure when user already exists', () async {
      // Arrange
      when(mockRepository.getCurrentUser()).thenAnswer(
        (_) async => Right(UserEntity(
          id: 1,
          fullName: 'Existing User',
          birthDate: birthDate,
          country: country,
          currency: currency,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        )),
      );

      // Act
      final result = await useCase(
        fullName: fullName,
        birthDate: birthDate,
        country: country,
        currency: currency,
      );

      // Assert
      expect(result.isLeft(), true);
      result.fold(
        (failure) {
          expect(failure, isA<ValidationFailure>());
          expect(
            (failure as ValidationFailure).message,
            contains('already exists'),
          );
        },
        (_) => fail('Should return failure'),
      );
      verifyNever(mockRepository.createUser(any));
    });

    test('should trim whitespace from full name', () async {
      // Arrange
      when(mockRepository.getCurrentUser())
          .thenAnswer((_) async => const Right(null));
      when(mockRepository.createUser(any))
          .thenAnswer((_) async => Right(UserEntity(
                id: 1,
                fullName: fullName,
                birthDate: birthDate,
                country: country,
                currency: currency,
                createdAt: DateTime.now(),
                updatedAt: DateTime.now(),
              )));

      // Act
      await useCase(
        fullName: '  $fullName  ',
        birthDate: birthDate,
        country: country,
        currency: currency,
      );

      // Assert
      verify(mockRepository.createUser(
        argThat(predicate<UserEntity>((user) => user.fullName == fullName)),
      ));
    });
  });
}
