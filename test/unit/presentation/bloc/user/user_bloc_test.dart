import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:personal_finance/core/errors/failures.dart';
import 'package:personal_finance/domain/entities/user_entity.dart';
import 'package:personal_finance/domain/usecases/user/get_current_user_usecase.dart';
import 'package:personal_finance/domain/usecases/user/create_user_usecase.dart';
import 'package:personal_finance/domain/usecases/user/update_user_profile_usecase.dart';
import 'package:personal_finance/domain/usecases/user/generate_user_identity_usecase.dart';
import 'package:personal_finance/presentation/bloc/user/user_bloc.dart';
import 'package:personal_finance/presentation/bloc/user/user_event.dart';
import 'package:personal_finance/presentation/bloc/user/user_state.dart';

import 'package:personal_finance/core/services/google_auth_service.dart';

import 'user_bloc_test.mocks.dart';

@GenerateMocks([
  GetCurrentUserUseCase,
  CreateUserUseCase,
  UpdateUserProfileUseCase,
  GenerateUserIdentityUseCase,
  GoogleAuthService,
])
void main() {
  late UserBloc bloc;
  late MockGetCurrentUserUseCase mockGetCurrentUser;
  late MockCreateUserUseCase mockCreateUser;
  late MockUpdateUserProfileUseCase mockUpdateUserProfile;
  late MockGenerateUserIdentityUseCase mockGenerateUserIdentity;
  late MockGoogleAuthService mockGoogleAuthService;

  setUp(() {
    mockGetCurrentUser = MockGetCurrentUserUseCase();
    mockCreateUser = MockCreateUserUseCase();
    mockUpdateUserProfile = MockUpdateUserProfileUseCase();
    mockGenerateUserIdentity = MockGenerateUserIdentityUseCase();
    mockGoogleAuthService = MockGoogleAuthService();

    // Default stubbing for identity generation
    when(mockGenerateUserIdentity.call(any)).thenAnswer((_) => Future.value());

    bloc = UserBloc(
      getCurrentUser: mockGetCurrentUser,
      createUser: mockCreateUser,
      updateUserProfile: mockUpdateUserProfile,
      generateUserIdentity: mockGenerateUserIdentity,
      googleAuthService: mockGoogleAuthService,
    );
  });

  tearDown(() {
    bloc.close();
  });

  group('UserBloc', () {
    final testUser = UserEntity(
      id: 1,
      fullName: 'Test User',
      birthDate: DateTime(1990, 1, 1),
      country: 'Colombia',
      currency: 'COP',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    test('initial state should be UserInitial', () {
      expect(bloc.state, const UserInitial());
    });

    group('GetCurrentUserEvent', () {
      blocTest<UserBloc, UserState>(
        'should emit [UserLoading, UserLoaded] when user exists',
        build: () {
          when(mockGetCurrentUser.call())
              .thenAnswer((_) async => Right(testUser));
          return bloc;
        },
        act: (bloc) => bloc.add(const GetCurrentUserEvent()),
        expect: () => [
          const UserLoading(),
          UserLoaded(testUser),
        ],
        verify: (_) {
          verify(mockGetCurrentUser.call());
        },
      );

      blocTest<UserBloc, UserState>(
        'should emit [UserLoading, UserEmpty] when no user exists',
        build: () {
          when(mockGetCurrentUser.call()).thenAnswer(
            (_) async => const Left(ValidationFailure('No user found')),
          );
          return bloc;
        },
        act: (bloc) => bloc.add(const GetCurrentUserEvent()),
        expect: () => [
          const UserLoading(),
          const UserEmpty(),
        ],
      );

      blocTest<UserBloc, UserState>(
        'should emit [UserLoading, UserError] on database failure',
        build: () {
          when(mockGetCurrentUser.call()).thenAnswer(
            (_) async => const Left(DatabaseFailure('Database error')),
          );
          return bloc;
        },
        act: (bloc) => bloc.add(const GetCurrentUserEvent()),
        expect: () => [
          const UserLoading(),
          const UserError('Database error'),
        ],
      );
    });

    group('CreateUserEvent', () {
      const fullName = 'New User';
      final birthDate = DateTime(1995, 6, 15);
      const country = 'Colombia';
      const currency = 'COP';

      blocTest<UserBloc, UserState>(
        'should emit [UserLoading, UserCreated] when user is created successfully',
        build: () {
          when(mockCreateUser.call(
            fullName: anyNamed('fullName'),
            birthDate: anyNamed('birthDate'),
            country: anyNamed('country'),
            currency: anyNamed('currency'),
          )).thenAnswer((_) async => Right(testUser));
          return bloc;
        },
        act: (bloc) => bloc.add(CreateUserEvent(
          fullName: fullName,
          birthDate: birthDate,
          country: country,
          currency: currency,
        )),
        expect: () => [
          const UserLoading(),
          UserCreated(testUser),
        ],
      );

      blocTest<UserBloc, UserState>(
        'should emit [UserLoading, UserError] when creation fails',
        build: () {
          when(mockCreateUser.call(
            fullName: anyNamed('fullName'),
            birthDate: anyNamed('birthDate'),
            country: anyNamed('country'),
            currency: anyNamed('currency'),
          )).thenAnswer(
            (_) async => const Left(ValidationFailure('User already exists')),
          );
          return bloc;
        },
        act: (bloc) => bloc.add(CreateUserEvent(
          fullName: fullName,
          birthDate: birthDate,
          country: country,
          currency: currency,
        )),
        expect: () => [
          const UserLoading(),
          const UserError('User already exists'),
        ],
      );
    });

    group('UpdateUserProfileEvent', () {
      blocTest<UserBloc, UserState>(
        'should emit [UserLoading, UserProfileUpdated] on success',
        build: () {
          when(mockUpdateUserProfile.call(
            userId: anyNamed('userId'),
            fullName: anyNamed('fullName'),
            birthDate: anyNamed('birthDate'),
            country: anyNamed('country'),
            currency: anyNamed('currency'),
          )).thenAnswer((_) async => Right(testUser));
          return bloc;
        },
        act: (bloc) => bloc.add(const UpdateUserProfileEvent(
          userId: 1,
          fullName: 'Updated Name',
        )),
        expect: () => [
          const UserLoading(),
          UserProfileUpdated(testUser),
        ],
      );
    });
  });
}
