import 'package:get_it/get_it.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:life_os_finance/data/datasources/local/database.dart';
import 'package:life_os_finance/data/datasources/local/i_user_local_data_source.dart';
import 'package:life_os_finance/data/datasources/local/user_local_data_source_impl.dart';
import 'package:life_os_finance/data/datasources/local/i_device_data_source.dart';
import 'package:life_os_finance/data/datasources/local/device_data_source_impl.dart';
import 'package:life_os_finance/data/datasources/remote/i_google_auth_data_source.dart';
import 'package:life_os_finance/data/datasources/remote/google_auth_data_source_impl.dart';
import 'package:life_os_finance/data/datasources/remote/i_mestocker_data_source.dart';
import 'package:life_os_finance/data/datasources/remote/me_stocker_data_source_impl.dart';
import 'package:life_os_finance/domain/repositories/i_user_repository.dart';
import 'package:life_os_finance/data/repositories/user_repository_impl.dart';
import 'package:life_os_finance/presentation/bloc/auth/auth_bloc.dart';
import 'package:life_os_finance/presentation/bloc/dashboard/dashboard_bloc.dart';
import 'package:life_os_finance/domain/usecases/get_financial_summary.dart';
import 'package:life_os_finance/domain/usecases/get_user_profile.dart';
import 'package:life_os_finance/domain/usecases/update_user_profile.dart';
import 'package:life_os_finance/domain/usecases/create_asset.dart';
import 'package:life_os_finance/domain/usecases/create_account_use_case.dart';
import 'package:life_os_finance/presentation/bloc/accounts/create_account_bloc.dart';
import 'package:life_os_finance/presentation/bloc/settings/settings_bloc.dart';
import 'package:life_os_finance/data/services/backup_service.dart';
import 'package:life_os_finance/core/security/i_security_service.dart';
import 'package:life_os_finance/core/security/security_service_impl.dart';
import 'package:shared_preferences/shared_preferences.dart';

final sl = GetIt.instance;

Future<void> init() async {
  // ! Features - Auth
  // Bloc
  sl.registerFactory(() => AuthBloc(repository: sl()));

  // Repository
  sl.registerLazySingleton<IUserRepository>(
    () => UserRepositoryImpl(
      localDataSource: sl(),
      googleAuthDataSource: sl(),
      deviceDataSource: sl(),
      meStockerDataSource: sl(),
      secureStorage: sl(),
      sharedPreferences: sl(),
    ),
  );

  // Data Sources
  sl.registerLazySingleton<IUserLocalDataSource>(
    () => UserLocalDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<IDeviceDataSource>(() => DeviceDataSourceImpl(sl()));
  sl.registerLazySingleton<IGoogleAuthDataSource>(
    () => GoogleAuthDataSourceImpl(secureStorage: sl()),
  );
  sl.registerLazySingleton(
    () => sl<IGoogleAuthDataSource>() as GoogleAuthDataSourceImpl,
  );
  sl.registerLazySingleton<IMeStockerDataSource>(
    () => MeStockerDataSourceImpl(),
  );

  // ! Features - Dashboard
  // Bloc
  sl.registerFactory(
    () => DashboardBloc(
      getFinancialSummary: sl(),
      getUserProfile: sl(),
      updateUserProfile: sl(),
    ),
  );

  // ! Features - Accounts
  // Bloc
  sl.registerFactory(() => CreateAccountBloc(createAccountUseCase: sl()));

  // Use Cases
  sl.registerLazySingleton(() => GetFinancialSummary(sl()));
  sl.registerLazySingleton(() => GetUserProfile(sl()));
  sl.registerLazySingleton(() => UpdateUserProfile(sl()));
  sl.registerLazySingleton(() => CreateAsset(sl()));
  sl.registerLazySingleton(() => CreateAccountUseCase(sl()));

  // Services
  sl.registerLazySingleton<IBackupService>(() => BackupServiceImpl());
  sl.registerLazySingleton<ISecurityService>(
    () => SecurityServiceImpl(secureStorage: sl()),
  );

  // Blocs
  sl.registerFactory(
    () => SettingsBloc(
      userRepository: sl(),
      backupService: sl(),
      googleAuthDataSource: sl(),
    ),
  );

  // ! External
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerLazySingleton(() => sharedPreferences);
  sl.registerLazySingleton(() => AppDatabase());
  sl.registerLazySingleton(() => DeviceInfoPlugin());
  sl.registerLazySingleton(() => const FlutterSecureStorage());

  // Initialize SecurityService
  await sl<ISecurityService>().init();
}
