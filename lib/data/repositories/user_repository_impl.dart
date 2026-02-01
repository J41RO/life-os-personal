import 'package:dartz/dartz.dart';
import 'package:life_os_finance/core/error/failures.dart';
import 'package:life_os_finance/data/datasources/local/i_user_local_data_source.dart';
import 'package:life_os_finance/data/datasources/remote/i_google_auth_data_source.dart';
import 'package:life_os_finance/data/datasources/local/i_device_data_source.dart';
import 'package:life_os_finance/data/datasources/remote/i_mestocker_data_source.dart';
import 'package:life_os_finance/domain/entities/user_profile.dart';
import 'package:life_os_finance/domain/entities/financial_entities.dart';
import 'package:life_os_finance/domain/repositories/i_user_repository.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserRepositoryImpl implements IUserRepository {
  final IUserLocalDataSource localDataSource;
  final IGoogleAuthDataSource? googleAuthDataSource;
  final IDeviceDataSource? deviceDataSource;
  final IMeStockerDataSource? meStockerDataSource;
  final FlutterSecureStorage secureStorage;
  final SharedPreferences sharedPreferences;

  UserRepositoryImpl({
    required this.localDataSource,
    this.googleAuthDataSource,
    this.deviceDataSource,
    this.meStockerDataSource,
    required this.sharedPreferences,
    this.secureStorage = const FlutterSecureStorage(),
  });

  @override
  Future<Either<Failure, UserProfile>> getUser() async {
    try {
      final user = await localDataSource.getUser();
      return Right(user);
    } catch (e) {
      return Left(CacheFailure());
    }
  }

  @override
  Future<Either<Failure, void>> saveUser(UserProfile user) async {
    try {
      await localDataSource.cacheUser(user);
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure());
    }
  }

  @override
  Future<Either<Failure, UserProfile>> signInAndRegisterFounder() async {
    try {
      if (googleAuthDataSource == null ||
          deviceDataSource == null ||
          meStockerDataSource == null) {
        return Left(ServerFailure());
      }
      final partialUser = await googleAuthDataSource!.signIn();
      final machineId = await deviceDataSource!.getMachineId();
      if (partialUser.email == null) {
        return Left(ServerFailure());
      }
      final isFounder = await meStockerDataSource!.validateAndRegisterFounder(
        email: partialUser.email!,
        machineId: machineId,
        name: partialUser.name,
      );
      final fullUser = UserProfile(
        id: partialUser.id,
        googleId: partialUser.googleId,
        name: partialUser.name,
        email: partialUser.email,
        birthDate: partialUser.birthDate,
        currency: partialUser.currency,
        privacyLevel: partialUser.privacyLevel,
        isFounder: isFounder,
      );
      await localDataSource.cacheUser(fullUser);
      return Right(fullUser);
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, void>> saveUserOnboardingData({
    required UserProfile user,
    required DateTime birthDate,
    required String pin,
  }) async {
    try {
      final updatedUser = UserProfile(
        id: user.id,
        googleId: user.googleId,
        name: user.name,
        email: user.email,
        currency: user.currency,
        privacyLevel: user.privacyLevel,
        isFounder: user.isFounder,
        birthDate: birthDate,
      );
      await localDataSource.cacheUser(updatedUser);
      await secureStorage.write(key: 'user_pin_${user.id}', value: pin);
      await sharedPreferences.setInt('user_pin_length_${user.id}', pin.length);
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure());
    }
  }

  @override
  Future<Either<Failure, bool>> verifyPin(String userId, String pin) async {
    try {
      final storedPin = await secureStorage.read(key: 'user_pin_$userId');
      return Right(storedPin == pin);
    } catch (e) {
      return Left(CacheFailure());
    }
  }

  @override
  Future<int> getInactivityTimeout() async {
    return sharedPreferences.getInt('inactivity_timeout_minutes') ?? 5;
  }

  @override
  Future<void> setInactivityTimeout(int minutes) async {
    await sharedPreferences.setInt('inactivity_timeout_minutes', minutes);
  }

  @override
  Future<int> getPinLength(String userId) async {
    return sharedPreferences.getInt('user_pin_length_$userId') ?? 4;
  }

  @override
  Future<Either<Failure, void>> createAccount(Account account) async {
    try {
      final user = await localDataSource.getUser();
      await localDataSource.saveAccount(account, user.id);
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure());
    }
  }

  @override
  Future<bool> hasPin(String userId) async {
    final pin = await secureStorage.read(key: 'user_pin_$userId');
    return pin != null && pin.isNotEmpty;
  }

  @override
  Future<Either<Failure, FinancialSummary>> getFinancialSummary() async {
    try {
      final summary = await localDataSource.getFinancialSummary();
      if (summary == null) {
        // Si no hay datos, retornamos ceros por defecto
        return Right(
          FinancialSummary(
            availableBalance: 0,
            totalAssets: 0,
            totalLiabilities: 0,
            netWorth: 0,
            accounts: const [],
            recentTransactions: const [],
          ),
        );
      }
      return Right(summary);
    } catch (e) {
      return Left(CacheFailure());
    }
  }

  @override
  Future<Either<Failure, void>> createAsset(Asset asset) async {
    try {
      final user = await localDataSource.getUser();
      await localDataSource.saveAsset(asset, user.id);
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure());
    }
  }

  @override
  Future<Either<Failure, List<Asset>>> getAssets() async {
    try {
      final user = await localDataSource.getUser();
      final assets = await localDataSource.getAssets(user.id);
      return Right(assets);
    } catch (e) {
      return Left(CacheFailure());
    }
  }

  @override
  Future<Either<Failure, void>> deleteAsset(String id) async {
    try {
      await localDataSource.deleteAsset(id);
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure());
    }
  }

  @override
  Future<Either<Failure, void>> factoryReset() async {
    try {
      await localDataSource.deleteAllData();
      await secureStorage.deleteAll();
      await sharedPreferences.clear();
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure());
    }
  }

  @override
  Future<Either<Failure, void>> seedDefaultCategories(String userId) async {
    try {
      await localDataSource.seedDefaultCategories(userId);
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure());
    }
  }

  @override
  Future<Either<Failure, void>> updateAccountBalance(
    String accountId,
    double newBalance,
  ) async {
    try {
      await localDataSource.updateAccountBalance(accountId, newBalance);
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure());
    }
  }
}
