import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mocktail/mocktail.dart';
import 'package:personal_finance/domain/entities/user_entity.dart';
import 'package:personal_finance/domain/entities/account_entity.dart';
import 'package:personal_finance/domain/entities/category_entity.dart';
import 'package:personal_finance/presentation/bloc/account/account_bloc.dart';
import 'package:personal_finance/presentation/bloc/account/account_event.dart';
import 'package:personal_finance/presentation/bloc/account/account_state.dart';
import 'package:personal_finance/presentation/bloc/category/category_bloc.dart';
import 'package:personal_finance/presentation/bloc/category/category_event.dart';
import 'package:personal_finance/presentation/bloc/category/category_state.dart';
import 'package:personal_finance/presentation/bloc/transaction/transaction_bloc.dart';
import 'package:personal_finance/presentation/bloc/transaction/transaction_event.dart';
import 'package:personal_finance/presentation/bloc/transaction/transaction_state.dart';
import 'package:personal_finance/presentation/bloc/user/user_bloc.dart';
import 'package:personal_finance/presentation/bloc/user/user_event.dart';
import 'package:personal_finance/presentation/bloc/user/user_state.dart';
import 'package:personal_finance/presentation/screens/transaction/transactions_list_screen.dart';

// Mocks
class MockTransactionBloc extends MockBloc<TransactionEvent, TransactionState>
    implements TransactionBloc {}

class MockUserBloc extends MockBloc<UserEvent, UserState> implements UserBloc {}

class MockAccountBloc extends MockBloc<AccountEvent, AccountState>
    implements AccountBloc {}

class MockCategoryBloc extends MockBloc<CategoryEvent, CategoryState>
    implements CategoryBloc {}

void main() {
  late MockTransactionBloc mockTransactionBloc;
  late MockUserBloc mockUserBloc;
  late MockAccountBloc mockAccountBloc;
  late MockCategoryBloc mockCategoryBloc;

  setUpAll(() async {
    await initializeDateFormatting('es', null);
    registerFallbackValue(const TransactionState());
    registerFallbackValue(const UserInitial());
    registerFallbackValue(const AccountInitial());
    registerFallbackValue(const CategoryInitial());
    registerFallbackValue(const GetTransactionsByAccountEvent(1));
    registerFallbackValue(const GetUserCategoriesEvent(userId: 1));
  });

  setUp(() {
    mockTransactionBloc = MockTransactionBloc();
    mockUserBloc = MockUserBloc();
    mockAccountBloc = MockAccountBloc();
    mockCategoryBloc = MockCategoryBloc();

    when(() => mockTransactionBloc.state).thenReturn(const TransactionState());
    when(() => mockUserBloc.state).thenReturn(UserLoaded(
      UserEntity(
        id: 1,
        fullName: 'Test User',
        birthDate: DateTime(1990),
        country: 'US',
        currency: 'USD',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
    ));

    // Default Account State with stream for BlocBuilder in dialog
    final accountsLoadedState = AccountsLoaded([
      AccountEntity(
        id: 1,
        userId: 1,
        name: 'Bank A',
        type: 'Bank',
        balance: 1000,
        initialBalance: 1000,
        currency: 'USD',
        isActive: true,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      AccountEntity(
        id: 2,
        userId: 1,
        name: 'Cash',
        type: 'Cash',
        balance: 50,
        initialBalance: 50,
        currency: 'USD',
        isActive: true,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
    ]);
    when(() => mockAccountBloc.state).thenReturn(accountsLoadedState);
    whenListen(mockAccountBloc, Stream.value(accountsLoadedState),
        initialState: accountsLoadedState);

    // Default Category State with stream for BlocBuilder in dialog
    final categoriesLoadedState = CategoriesLoaded([
      CategoryEntity(
        id: 1,
        userId: 1,
        name: 'Food',
        type: 'expense',
        icon: 'restaurant',
        color: '#FF5733',
        isActive: true,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      CategoryEntity(
        id: 2,
        userId: 1,
        name: 'Salary',
        type: 'income',
        icon: 'attach_money',
        color: '#33FF57',
        isActive: true,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
    ]);
    when(() => mockCategoryBloc.state).thenReturn(categoriesLoadedState);
    whenListen(mockCategoryBloc, Stream.value(categoriesLoadedState),
        initialState: categoriesLoadedState);
  });

  Widget createWidgetUnderTest() {
    return MultiBlocProvider(
      providers: [
        BlocProvider<TransactionBloc>.value(value: mockTransactionBloc),
        BlocProvider<UserBloc>.value(value: mockUserBloc),
        BlocProvider<AccountBloc>.value(value: mockAccountBloc),
        BlocProvider<CategoryBloc>.value(value: mockCategoryBloc),
      ],
      child: MaterialApp(
        builder: (context, child) {
          // Re-provide blocs to ensure dialogs have access
          return MultiBlocProvider(
            providers: [
              BlocProvider<TransactionBloc>.value(value: mockTransactionBloc),
              BlocProvider<UserBloc>.value(value: mockUserBloc),
              BlocProvider<AccountBloc>.value(value: mockAccountBloc),
              BlocProvider<CategoryBloc>.value(value: mockCategoryBloc),
            ],
            child: child!,
          );
        },
        home: const TransactionsListScreen(),
      ),
    );
  }

  testWidgets('Filter icon opens dialog with Account Selector',
      (WidgetTester tester) async {
    // Arrange
    await tester.pumpWidget(createWidgetUnderTest());
    await tester.pumpAndSettle(); // Wait for widget to fully build

    // Act - Find the filter button by icon
    final filterBtn = find.byIcon(Icons.filter_list);
    expect(filterBtn, findsOneWidget); // Verify button exists

    await tester.tap(filterBtn);
    await tester.pumpAndSettle(); // Wait for dialog

    // Assert
    // Currently checks for "Advanced Filters Coming Soon" SnackBar -> We Expect Dialog
    // So if it finds the SnackBar, the test will fail on finding "Account" dropdown.

    // We expect a Dialog with "Filtros" title
    expect(find.text('Filtros'), findsOneWidget);

    // We expect a label for Account filter
    expect(find.text('Por Cuenta:'), findsOneWidget);

    // Select Account 'Bank A'
    await tester.tap(find.text('Todas las cuentas'));
    await tester.pumpAndSettle();

    // Find DropdownItem with 'Bank A'.
    // Depending on Dropdown implementation, it might be in a separate route.
    await tester.tap(find.text('Bank A').last);
    await tester.pumpAndSettle();

    // Tap Apply
    final applyButton = find.text('Aplicar');
    expect(applyButton, findsOneWidget);
    await tester.ensureVisible(applyButton);
    await tester.tap(applyButton);
    await tester.pumpAndSettle();

    // Verify Bloc Event
    verify(() => mockTransactionBloc
        .add(any(that: isA<GetTransactionsByAccountEvent>()))).called(1);
  });
}
