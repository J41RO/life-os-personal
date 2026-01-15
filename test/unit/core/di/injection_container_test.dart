import 'package:flutter_test/flutter_test.dart';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:personal_finance/core/di/injection_container.dart' as di;
import 'package:personal_finance/data/datasources/local/database_helper.dart';
import 'package:personal_finance/domain/repositories/user_repository.dart';
import 'package:personal_finance/domain/repositories/account_repository.dart';
import 'package:personal_finance/domain/usecases/user/get_current_user_usecase.dart';
import 'package:personal_finance/presentation/bloc/user/user_bloc.dart';

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    await di.init();
  });

  tearDown(() {
    di.sl.reset();
  });

  group('Dependency Injection', () {
    test('should register DatabaseHelper', () {
      expect(di.sl<DatabaseHelper>(), isA<DatabaseHelper>());
    });

    test('should register UserRepository', () {
      expect(di.sl<UserRepository>(), isA<UserRepository>());
    });

    test('should register AccountRepository', () {
      expect(di.sl<AccountRepository>(), isA<AccountRepository>());
    });

    test('should register GetCurrentUserUseCase', () {
      expect(di.sl<GetCurrentUserUseCase>(), isA<GetCurrentUserUseCase>());
    });

    test('should register UserBloc as factory', () {
      final bloc1 = di.sl<UserBloc>();
      final bloc2 = di.sl<UserBloc>();

      expect(bloc1, isA<UserBloc>());
      expect(bloc2, isA<UserBloc>());
      expect(bloc1, isNot(same(bloc2))); // Factory creates new instances

      bloc1.close();
      bloc2.close();
    });

    test('should register DatabaseHelper as singleton', () {
      final db1 = di.sl<DatabaseHelper>();
      final db2 = di.sl<DatabaseHelper>();

      expect(db1, same(db2)); // Same instance
    });
  });
}
