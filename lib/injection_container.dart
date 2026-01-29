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
    () => GoogleAuthDataSourceImpl(),
  );
  sl.registerLazySingleton<IMeStockerDataSource>(
    () => MeStockerDataSourceImpl(),
  );

  // ! External
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerLazySingleton(() => sharedPreferences);
  sl.registerLazySingleton(() => AppDatabase());
  sl.registerLazySingleton(() => DeviceInfoPlugin());
  sl.registerLazySingleton(() => const FlutterSecureStorage());
}
