import 'package:get_it/get_it.dart';
import '../../data/datasources/local/database_helper.dart';
import '../../data/datasources/budget_local_datasource.dart';
import '../../data/repositories/user_repository_impl.dart';
import '../../data/repositories/account_repository_impl.dart';
import '../../data/repositories/category_repository_impl.dart';
import '../../data/repositories/transaction_repository_impl.dart';
import '../../data/repositories/budget_repository_impl.dart';
import '../../domain/repositories/user_repository.dart';
import '../../domain/repositories/account_repository.dart';
import '../../domain/repositories/category_repository.dart';
import '../../domain/repositories/transaction_repository.dart';
import '../../domain/repositories/budget_repository.dart';
import '../../domain/repositories/payee_repository.dart';
import '../../domain/usecases/user/get_current_user_usecase.dart';
import '../../domain/usecases/user/create_user_usecase.dart';
import '../../domain/usecases/user/update_user_profile_usecase.dart';
import '../../domain/usecases/account/create_account_usecase.dart';
import '../../domain/usecases/account/get_user_accounts_usecase.dart';
import '../../domain/usecases/account/update_account_balance_usecase.dart';
import '../../domain/usecases/account/get_total_balance_usecase.dart';
import '../../domain/usecases/account/deactivate_account_usecase.dart';
import '../../domain/usecases/account/update_account_usecase.dart';
import '../../domain/usecases/account/delete_account_usecase.dart';
import '../../domain/usecases/category/create_category_usecase.dart';
import '../../domain/usecases/category/get_user_categories_usecase.dart';

import '../../domain/usecases/category/get_category_hierarchy_usecase.dart';
import '../../domain/usecases/category/deactivate_category_usecase.dart';
import '../../domain/usecases/category/reorder_categories_usecase.dart';
import '../../domain/usecases/category/update_category_usecase.dart';
import '../../domain/usecases/category/merge_categories_usecase.dart';
import '../../domain/usecases/transaction/update_transaction_usecase.dart';
import '../../domain/usecases/transaction/delete_transaction_usecase.dart';
import '../../domain/usecases/transaction/create_expense_usecase.dart';
import '../../domain/usecases/transaction/create_income_usecase.dart';
import '../../domain/usecases/transaction/create_transfer_usecase.dart';
import '../../domain/usecases/transaction/get_monthly_transactions_usecase.dart';
import '../../domain/usecases/transaction/get_transactions_by_account_usecase.dart';
import '../../domain/usecases/transaction/get_transactions_by_category_usecase.dart';
import '../../domain/usecases/transaction/calculate_monthly_expenses_usecase.dart';
import '../../domain/usecases/transaction/calculate_monthly_income_usecase.dart';
import '../../domain/usecases/transaction/get_exchange_rate_usecase.dart';
import '../../domain/usecases/transaction/search_transactions_usecase.dart';
import '../../domain/usecases/transaction/get_transactions_by_type_usecase.dart';
import '../../domain/usecases/transaction/export_transactions_usecase.dart';
import '../../domain/usecases/budget/calculate_budget_summary_usecase.dart';
import '../../domain/usecases/budget/check_budget_threshold_usecase.dart';
import '../../domain/usecases/budget/create_or_update_budget_usecase.dart';
import '../../domain/usecases/budget/delete_budget_usecase.dart';
import '../../domain/usecases/budget/get_monthly_budgets_usecase.dart';
import '../../presentation/bloc/user/user_bloc.dart';
import '../../presentation/bloc/account/account_bloc.dart';
import '../../presentation/bloc/category/category_bloc.dart';
import '../../presentation/bloc/transaction/transaction_bloc.dart';
import '../../presentation/bloc/budget/budget_bloc.dart';
import '../../presentation/screens/splash/bloc/splash_bloc.dart';
import '../../features/monitoring/domain/usecases/get_local_license_info_usecase.dart';
import '../../features/monitoring/presentation/bloc/license/license_bloc.dart';
import '../../features/monitoring/data/datasources/monitoring_remote_datasource.dart';
import '../../features/monitoring/data/datasources/local_version_datasource.dart';
import '../../features/monitoring/data/repositories/monitoring_repository_impl.dart';
import '../../features/monitoring/domain/repositories/monitoring_repository.dart';
import '../../features/monitoring/domain/usecases/check_startup_status_usecase.dart';
import '../../features/monitoring/domain/repositories/device_repository.dart';
import '../../features/monitoring/data/repositories/device_repository_impl.dart';
import '../../features/monitoring/domain/usecases/register_device_usecase.dart';
import '../../data/repositories/payee_repository_impl.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../../features/monitoring/domain/usecases/check_update_usecase.dart';
import '../../features/monitoring/presentation/bloc/update/update_bloc.dart';
import '../../domain/usecases/settings/save_exchange_rate_usecase.dart';
import '../../domain/usecases/settings/backup_database_usecase.dart';
import '../../domain/usecases/settings/restore_database_usecase.dart';
import '../../domain/usecases/settings/get_exchange_rates_usecase.dart';
import '../../presentation/bloc/exchange_rate/exchange_rate_bloc.dart';
import '../../domain/usecases/payee/get_payees_usecase.dart';
import '../../domain/usecases/payee/create_payee_usecase.dart';
import '../../domain/usecases/payee/update_payee_usecase.dart';

import '../../domain/usecases/payee/delete_payee_usecase.dart';
import '../../presentation/bloc/payee/payee_bloc.dart';
import '../../domain/repositories/security_repository.dart';
import '../../data/repositories/security_repository_impl.dart';
import '../../presentation/bloc/security/security_bloc.dart';
import 'package:local_auth/local_auth.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Service locator instance
final sl = GetIt.instance;

/// Initialize dependency injection
Future<void> init() async {
  //! Features - Blocs
  sl.registerFactory(
    () => UserBloc(
      getCurrentUser: sl(),
      createUser: sl(),
      updateUserProfile: sl(),
    ),
  );

  sl.registerFactory(
    () => ExchangeRateBloc(
      getExchangeRates: sl(),
      saveExchangeRate: sl(),
    ),
  );

  sl.registerFactory(
    () => AccountBloc(
      createAccount: sl(),
      getUserAccounts: sl(),
      updateAccountBalance: sl(),
      getTotalBalance: sl(),
      deactivateAccount: sl(),
      updateAccount: sl(),
      deleteAccount: sl(),
    ),
  );

  sl.registerFactory(
    () => CategoryBloc(
      createCategory: sl(),
      getUserCategories: sl(),
      getCategoryHierarchy: sl(),
      deactivateCategory: sl(),
      reorderCategories: sl(),
      updateCategory: sl(),
      mergeCategories: sl(),
    ),
  );

  sl.registerFactory(
    () => TransactionBloc(
      createExpense: sl(),
      createIncome: sl(),
      createTransfer: sl(),
      getMonthlyTransactions: sl(),
      getTransactionsByAccount: sl(),
      getTransactionsByCategory: sl(),
      calculateMonthlyExpenses: sl(),
      calculateMonthlyIncome: sl(),
      updateTransaction: sl(),
      deleteTransaction: sl(),
      getTransactionsByType: sl(),
      getExchangeRate: sl(),
      searchTransactions: sl(),
      getCurrentUser: sl(),
      checkBudgetThreshold: sl(),
    ),
  );

  sl.registerFactory(
    () => BudgetBloc(
      getMonthlyBudgets: sl(),
      createOrUpdateBudget: sl(),
      deleteBudget: sl(),
      calculateBudgetSummary: sl(),
    ),
  );

  sl.registerFactory(
    () => PayeeBloc(
      getPayees: sl(),
      createPayee: sl(),
      updatePayee: sl(),
      deletePayee: sl(),
    ),
  );

  sl.registerFactory(
    () => SplashBloc(
      checkStartupStatusUseCase: sl(),
      registerDeviceUseCase: sl(),
    ),
  );

  sl.registerFactory(
    () => LicenseBloc(
      getLocalLicenseInfo: sl(),
      deviceRepository: sl(),
    ),
  );

  sl.registerFactory(
    () => UpdateBloc(
      checkUpdate: sl(),
    ),
  );

  sl.registerFactory(
    () => SecurityBloc(
      securityRepository: sl(),
    ),
  );

  //! Use cases - Device
  sl.registerLazySingleton(() => RegisterDeviceUseCase(sl()));

  //! Use cases - User
  sl.registerLazySingleton(() => GetCurrentUserUseCase(sl()));
  sl.registerLazySingleton(() => CreateUserUseCase(sl()));
  sl.registerLazySingleton(() => UpdateUserProfileUseCase(sl()));

  //! Use cases - License
  sl.registerLazySingleton(() => GetLocalLicenseInfoUseCase(sl()));

  //! Use cases - Account
  sl.registerLazySingleton(() => CreateAccountUseCase(sl()));
  sl.registerLazySingleton(() => GetUserAccountsUseCase(sl()));
  sl.registerLazySingleton(() => UpdateAccountBalanceUseCase(sl()));
  sl.registerLazySingleton(() => GetTotalBalanceUseCase(
        accountRepository: sl(),
        transactionRepository: sl(),
        userRepository: sl(),
      ));
  sl.registerLazySingleton(() => DeactivateAccountUseCase(sl()));
  sl.registerLazySingleton(() => UpdateAccountUseCase(sl()));
  sl.registerLazySingleton(() => DeleteAccountUseCase(sl()));

  //! Use cases - Category
  sl.registerLazySingleton(() => CreateCategoryUseCase(sl()));
  sl.registerLazySingleton(() => GetUserCategoriesUseCase(sl()));
  sl.registerLazySingleton(() => GetCategoryHierarchyUseCase(sl()));
  sl.registerLazySingleton(() => DeactivateCategoryUseCase(sl()));
  sl.registerLazySingleton(() => ReorderCategoriesUseCase(sl()));
  sl.registerLazySingleton(() => UpdateCategoryUseCase(sl()));
  sl.registerLazySingleton(() => MergeCategoriesUseCase(sl()));

  //! Use cases - Transaction
  sl.registerLazySingleton(() => CreateExpenseUseCase(
        transactionRepository: sl(),
        accountRepository: sl(),
        updateAccountBalance: sl(),
      ));
  sl.registerLazySingleton(() => CreateIncomeUseCase(
        transactionRepository: sl(),
        accountRepository: sl(),
        updateAccountBalance: sl(),
      ));
  sl.registerLazySingleton(() => CreateTransferUseCase(
        transactionRepository: sl(),
        accountRepository: sl(),
        updateAccountBalance: sl(),
      ));
  sl.registerLazySingleton(() => UpdateTransactionUseCase(sl()));
  sl.registerLazySingleton(() => DeleteTransactionUseCase(sl()));
  sl.registerLazySingleton(() => GetMonthlyTransactionsUseCase(sl()));
  sl.registerLazySingleton(() => GetTransactionsByAccountUseCase(sl()));
  sl.registerLazySingleton(() => GetTransactionsByCategoryUseCase(sl()));
  sl.registerLazySingleton(() => CalculateMonthlyExpensesUseCase(sl(), sl()));
  sl.registerLazySingleton(() => CalculateMonthlyIncomeUseCase(sl(), sl()));
  sl.registerLazySingleton(() => GetTransactionsByTypeUseCase(sl()));
  sl.registerLazySingleton(() => GetExchangeRateUseCase(sl()));
  sl.registerLazySingleton(() => SearchTransactionsUseCase(sl()));
  sl.registerLazySingleton(() => ExportTransactionsUseCase(
        transactionRepository: sl(),
        accountRepository: sl(),
        categoryRepository: sl(),
      ));

  // Use cases - Settings (Exchange Rate)
  sl.registerLazySingleton(() => SaveExchangeRateUseCase(sl()));
  sl.registerLazySingleton(() => BackupDatabaseUseCase(sl()));
  sl.registerLazySingleton(() => RestoreDatabaseUseCase(sl()));
  sl.registerLazySingleton(() => GetExchangeRatesUseCase(sl()));

  // Use cases - Payee
  sl.registerLazySingleton(() => GetPayeesUseCase(sl()));
  sl.registerLazySingleton(() => CreatePayeeUseCase(sl()));
  sl.registerLazySingleton(() => UpdatePayeeUseCase(sl()));
  sl.registerLazySingleton(() => DeletePayeeUseCase(sl()));

  //! Use cases - Budget
  sl.registerLazySingleton(() => CreateOrUpdateBudgetUseCase(sl()));
  sl.registerLazySingleton(() => GetMonthlyBudgetsUseCase(sl()));
  sl.registerLazySingleton(() => DeleteBudgetUseCase(sl()));
  sl.registerLazySingleton(() => CalculateBudgetSummaryUseCase(sl()));
  sl.registerLazySingleton(() => CheckBudgetThresholdUseCase(sl()));

  //! Use cases - Monitoring
  sl.registerLazySingleton(() => CheckStartupStatusUseCase(sl()));
  sl.registerLazySingleton(() => CheckUpdateUseCase(sl()));

  //! Repository
  sl.registerLazySingleton<UserRepository>(
    () => UserRepositoryImpl(databaseHelper: sl()),
  );
  sl.registerLazySingleton<AccountRepository>(
    () => AccountRepositoryImpl(databaseHelper: sl()),
  );
  sl.registerLazySingleton<CategoryRepository>(
    () => CategoryRepositoryImpl(databaseHelper: sl()),
  );
  sl.registerLazySingleton<TransactionRepository>(
    () => TransactionRepositoryImpl(
      databaseHelper: sl(),
      dio: sl(),
    ),
  );
  sl.registerLazySingleton<BudgetRepository>(
    () => BudgetRepositoryImpl(localDataSource: sl()),
  );
  sl.registerLazySingleton<MonitoringRepository>(
    () => MonitoringRepositoryImpl(
      remoteDataSource: sl(),
      localDataSource: sl(),
    ),
  );
  sl.registerLazySingleton<DeviceRepository>(
    () => DeviceRepositoryImpl(
      dio: sl(),
      sharedPreferences: sl(),
      uuid: sl(),
    ),
  );

  sl.registerLazySingleton<PayeeRepository>(
    () => PayeeRepositoryImpl(sl()),
  );

  sl.registerLazySingleton<SecurityRepository>(
    () => SecurityRepositoryImpl(
      secureStorage: sl(),
      localAuth: sl(),
      sharedPreferences: sl(),
    ),
  );

  //! Data sources
  sl.registerLazySingleton<BudgetLocalDataSource>(
    () => BudgetLocalDataSourceImpl(databaseHelper: sl()),
  );

  //! Data sources
  sl.registerLazySingleton(() => DatabaseHelper.instance);

  sl.registerLazySingleton<MonitoringRemoteDataSource>(
    () => MonitoringRemoteDataSourceImpl(dio: sl()),
  );
  sl.registerLazySingleton<LocalVersionDataSource>(
    () => LocalVersionDataSourceImpl(),
  );

  //! External
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerLazySingleton(() => sharedPreferences);
  sl.registerLazySingleton(() => const Uuid());
  sl.registerLazySingleton(() => Dio());
  sl.registerLazySingleton(() => const FlutterSecureStorage());
  sl.registerLazySingleton(() => LocalAuthentication());
}
