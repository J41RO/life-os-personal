import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:personal_finance/core/errors/failures.dart';
import 'package:personal_finance/domain/entities/user_entity.dart';
import 'package:personal_finance/domain/repositories/user_repository.dart';
import 'package:personal_finance/domain/usecases/user/update_user_profile_usecase.dart';

import 'update_user_profile_usecase_test.mocks.dart';

@GenerateMocks([UserRepository])
void main() {
  late UpdateUserProfileUseCase useCase;
  late MockUserRepository mockRepository;

  setUp(() {
    mockRepository = MockUserRepository();
    useCase = UpdateUserProfileUseCase(mockRepository);
  });

  group('UpdateUserProfileUseCase', () {
    final testUser = UserEntity(
      id: 1,
      fullName: 'Test User',
      birthDate: DateTime(1990, 1, 1),
      country: 'Colombia',
      currency: 'COP',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    test('should update user successfully', () async {
      // Arrange
      when(mockRepository.getUser(1)).thenAnswer((_) async => Right(testUser));
      when(mockRepository.updateUser(any)).thenAnswer(
          (_) async => Right(testUser.copyWith(fullName: 'Updated')));

      // Act
      final result = await useCase(
        userId: 1,
        fullName: 'Updated',
      );

      // Assert
      expect(result.isRight(), true);
      verify(mockRepository.getUser(1));
      verify(mockRepository.updateUser(any));
    });

    test('should return ValidationFailure when name is empty', () async {
      // Arrange
      when(mockRepository.getUser(1)).thenAnswer((_) async => Right(testUser));

      // Act
      final result = await useCase(
        userId: 1,
        fullName: '',
      );

      // Assert
      expect(result.isLeft(), true);
      result.fold(
        (failure) => expect(failure, isA<ValidationFailure>()),
        (_) => fail('Should return failure'),
      );
      verifyNever(mockRepository.updateUser(any));
    });

    test('should return ValidationFailure when birthDate is in future',
        () async {
      // Arrange
      when(mockRepository.getUser(1)).thenAnswer((_) async => Right(testUser));

      // Act
      final result = await useCase(
        userId: 1,
        birthDate: DateTime.now().add(const Duration(days: 1)),
      );

      // Assert
      expect(result.isLeft(), true);
      result.fold(
        (failure) => expect(failure, isA<ValidationFailure>()),
        (_) => fail('Should return failure'),
      );
    });

    test('should return failure when user not found', () async {
      // Arrange
      when(mockRepository.getUser(1)).thenAnswer(
          (_) async => const Left(DatabaseFailure('User not found')));

      // Act
      final result = await useCase(
        userId: 1,
        fullName: 'Updated',
      );

      // Assert
      expect(result.isLeft(), true);
      verifyNever(mockRepository.updateUser(any));
    });
  });
}
