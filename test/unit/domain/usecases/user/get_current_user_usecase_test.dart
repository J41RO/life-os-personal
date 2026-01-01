import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:personal_finance/core/errors/failures.dart';
import 'package:personal_finance/domain/entities/user_entity.dart';
import 'package:personal_finance/domain/repositories/user_repository.dart';
import 'package:personal_finance/domain/usecases/user/get_current_user_usecase.dart';

import 'get_current_user_usecase_test.mocks.dart';

@GenerateMocks([UserRepository])
void main() {
  late GetCurrentUserUseCase useCase;
  late MockUserRepository mockRepository;

  setUp(() {
    mockRepository = MockUserRepository();
    useCase = GetCurrentUserUseCase(mockRepository);
  });

  group('GetCurrentUserUseCase', () {
    final testUser = UserEntity(
      id: 1,
      fullName: 'Test User',
      birthDate: DateTime(1990, 1, 1),
      country: 'Colombia',
      currency: 'COP',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    test('should return user when user exists', () async {
      // Arrange
      when(mockRepository.getCurrentUser())
          .thenAnswer((_) async => Right(testUser));

      // Act
      final result = await useCase();

      // Assert
      expect(result, Right(testUser));
      verify(mockRepository.getCurrentUser());
      verifyNoMoreInteractions(mockRepository);
    });

    test('should return ValidationFailure when no user exists', () async {
      // Arrange
      when(mockRepository.getCurrentUser())
          .thenAnswer((_) async => const Right(null));

      // Act
      final result = await useCase();

      // Assert
      expect(result.isLeft(), true);
      result.fold(
        (failure) => expect(failure, isA<ValidationFailure>()),
        (_) => fail('Should return failure'),
      );
    });

    test('should return failure when repository fails', () async {
      // Arrange
      when(mockRepository.getCurrentUser()).thenAnswer(
          (_) async => const Left(DatabaseFailure('Database error')));

      // Act
      final result = await useCase();

      // Assert
      expect(result.isLeft(), true);
      result.fold(
        (failure) => expect(failure, isA<DatabaseFailure>()),
        (_) => fail('Should return failure'),
      );
    });
  });
}
