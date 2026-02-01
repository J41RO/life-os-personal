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
import 'package:life_os_finance/data/repositories/debt_repository_impl.dart';
import 'package:life_os_finance/domain/repositories/i_debt_repository.dart';
import 'package:life_os_finance/presentation/bloc/auth/auth_bloc.dart';
import 'package:life_os_finance/data/repositories/category_repository_impl.dart';
import 'package:life_os_finance/domain/repositories/i_category_repository.dart';
import 'package:life_os_finance/presentation/bloc/category/category_bloc.dart';
import 'package:life_os_finance/presentation/bloc/dashboard/dashboard_bloc.dart';
import 'package:life_os_finance/presentation/bloc/debt/debt_cubit.dart';
import 'package:life_os_finance/presentation/bloc/asset/asset_cubit.dart';
import 'package:life_os_finance/domain/usecases/get_financial_summary.dart';
import 'package:life_os_finance/domain/usecases/get_user_profile.dart';
import 'package:life_os_finance/domain/usecases/update_user_profile.dart';
import 'package:life_os_finance/domain/usecases/get_emergency_fund_status_use_case.dart';
import 'package:life_os_finance/domain/usecases/create_asset.dart';
import 'package:life_os_finance/domain/usecases/get_assets_use_case.dart';
import 'package:life_os_finance/domain/usecases/delete_asset_use_case.dart';
import 'package:life_os_finance/domain/usecases/create_debt_use_case.dart';
import 'package:life_os_finance/domain/usecases/get_debts_use_case.dart';
import 'package:life_os_finance/domain/usecases/delete_debt_use_case.dart';
import 'package:life_os_finance/domain/usecases/create_account_use_case.dart';
import 'package:life_os_finance/domain/usecases/create_transaction_use_case.dart';
import 'package:life_os_finance/domain/usecases/update_account_balance_use_case.dart';
import 'package:life_os_finance/domain/repositories/i_transaction_repository.dart';
import 'package:life_os_finance/data/repositories/transaction_repository_impl.dart';
import 'package:life_os_finance/presentation/bloc/transactions/transaction_bloc.dart';
import 'package:life_os_finance/presentation/bloc/accounts/create_account_bloc.dart';
import 'package:life_os_finance/presentation/bloc/settings/settings_bloc.dart';
import 'package:life_os_finance/data/repositories/budget_repository_impl.dart';
import 'package:life_os_finance/domain/repositories/i_budget_repository.dart';
import 'package:life_os_finance/presentation/bloc/budget/budget_bloc.dart';
import 'package:life_os_finance/domain/usecases/set_budget_use_case.dart';
import 'package:life_os_finance/domain/usecases/get_budgets_use_case.dart';
import 'package:life_os_finance/domain/usecases/delete_budget_use_case.dart';
import 'package:life_os_finance/domain/usecases/get_budget_progress_use_case.dart';
import 'package:life_os_finance/domain/usecases/generate_budget_notifications_use_case.dart';
import 'package:life_os_finance/domain/usecases/get_budget_suggestion_use_case.dart';
import 'package:life_os_finance/domain/usecases/get_budget_trend_data_use_case.dart';
import 'package:life_os_finance/domain/usecases/calculate_retroactive_history_use_case.dart';
import 'package:life_os_finance/data/repositories/notification_repository_impl.dart';
import 'package:life_os_finance/domain/repositories/i_notification_repository.dart';
import 'package:life_os_finance/presentation/bloc/notification/notification_bloc.dart';
import 'package:life_os_finance/data/services/backup_service.dart';
import 'package:life_os_finance/data/services/update_service.dart';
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
      sharedPreferences: sl(),
      secureStorage: sl(),
    ),
  );
  sl.registerLazySingleton<ICategoryRepository>(
    () => CategoryRepositoryImpl(localDataSource: sl()),
  );
  sl.registerLazySingleton<ITransactionRepository>(
    () => TransactionRepositoryImpl(sl()),
  );
  sl.registerLazySingleton<IDebtRepository>(
    () => DebtRepositoryImpl(localDataSource: sl()),
  );
  sl.registerLazySingleton<IBudgetRepository>(() => BudgetRepositoryImpl(sl()));
  sl.registerLazySingleton<INotificationRepository>(
    () => NotificationRepositoryImpl(sl()),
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
      getEmergencyFundStatus: sl(),
    ),
  );
  sl.registerFactory(() => CategoryBloc(repository: sl()));

  // ! Features - Accounts
  // Bloc
  sl.registerFactory(() => CreateAccountBloc(createAccountUseCase: sl()));
  sl.registerFactory(
    () => TransactionBloc(
      createTransaction: sl(),
      updateAccountBalance: sl(),
      repository: sl(),
    ),
  );
  sl.registerFactory(
    () => BudgetBloc(
      setBudget: sl(),
      getBudgets: sl(),
      deleteBudget: sl(),
      getBudgetProgress: sl(),
      generateNotifications: sl(),
      calculateRetroactiveHistory: sl(),
      budgetRepository: sl(),
    ),
  );
  sl.registerFactory(() => NotificationBloc(repository: sl()));
  sl.registerFactory(
    () => DebtCubit(getDebts: sl(), createDebt: sl(), deleteDebt: sl()),
  );
  sl.registerFactory(
    () => AssetCubit(getAssets: sl(), createAsset: sl(), deleteAsset: sl()),
  );

  // Use Cases
  sl.registerLazySingleton(() => GetFinancialSummary(sl()));
  sl.registerLazySingleton(() => GetUserProfile(sl()));
  sl.registerLazySingleton(() => UpdateUserProfile(sl()));
  sl.registerLazySingleton(() => CreateAsset(sl()));
  sl.registerLazySingleton(() => GetAssetsUseCase(sl()));
  sl.registerLazySingleton(() => DeleteAssetUseCase(sl()));
  sl.registerLazySingleton(
    () => CreateDebtUseCase(repository: sl(), userRepository: sl()),
  );
  sl.registerLazySingleton(
    () => GetDebtsUseCase(repository: sl(), userRepository: sl()),
  );
  sl.registerLazySingleton(() => DeleteDebtUseCase(repository: sl()));
  sl.registerLazySingleton(() => CreateAccountUseCase(sl()));
  sl.registerLazySingleton(() => CreateTransactionUseCase(sl()));
  sl.registerLazySingleton(() => UpdateAccountBalanceUseCase(sl()));
  sl.registerLazySingleton(() => SetBudgetUseCase(sl()));
  sl.registerLazySingleton(() => GetBudgetsUseCase(sl()));
  sl.registerLazySingleton(() => DeleteBudgetUseCase(sl()));
  sl.registerLazySingleton(() => GetBudgetProgressUseCase(sl()));
  sl.registerLazySingleton(
    () => GenerateBudgetNotificationsUseCase(
      notificationRepository: sl(),
      categoryRepository: sl(),
    ),
  );
  sl.registerLazySingleton(() => GetBudgetSuggestionUseCase(sl(), sl()));
  sl.registerLazySingleton(() => GetBudgetTrendDataUseCase(sl(), sl()));
  sl.registerLazySingleton(() => CalculateRetroactiveHistoryUseCase(sl()));
  sl.registerLazySingleton(
    () => GetEmergencyFundStatusUseCase(
      userRepository: sl(),
      transactionRepository: sl(),
    ),
  );

  // Services
  sl.registerLazySingleton<IBackupService>(() => BackupServiceImpl());
  sl.registerLazySingleton<ISecurityService>(
    () => SecurityServiceImpl(secureStorage: sl()),
  );
  // Servicio de actualizaciones - verifica y descarga nuevas versiones
  sl.registerLazySingleton(() => UpdateService());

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
