import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:personal_finance/presentation/screens/account/account_details_screen.dart';
import 'package:personal_finance/presentation/bloc/account/account_bloc.dart';
import 'package:personal_finance/presentation/bloc/account/account_event.dart';
import 'package:personal_finance/presentation/bloc/account/account_state.dart';
import 'package:personal_finance/domain/entities/account_entity.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

// Mock AccountBloc
class MockAccountBloc extends Mock implements AccountBloc {}

void main() {
  late MockAccountBloc mockAccountBloc;

  setUp(() async {
    await initializeDateFormatting('es', null);
    mockAccountBloc = MockAccountBloc();
    registerFallbackValue(const DeleteAccountEvent(accountId: 1, userId: 1));
    registerFallbackValue(const AccountInitial());
  });

  // Mock AccountEntity
  final tAccount = AccountEntity(
    id: 1,
    userId: 1,
    name: 'Test Account',
    type: 'bank',
    balance: 1000,
    initialBalance: 1000,
    currency: 'USD',
    isActive: true,
    createdAt: DateTime.now(),
    updatedAt: DateTime.now(),
  );

  testWidgets('Debe mostrar botón Eliminar, diálogo de advertencia y confirmar',
      (WidgetTester tester) async {
    debugPrint('TEST: STARTING');

    // Setup Bloc Stub
    when(() => mockAccountBloc.state).thenReturn(const AccountInitial());
    when(() => mockAccountBloc.stream)
        .thenAnswer((_) => Stream.value(const AccountInitial()));
    // Check if add needs stubbing (usually not in mocktail strict mode unless verification fails, but good practice if it returns Future)
    // AccountBloc.add returns void.

    // 1. Renderizar la pantalla
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [Locale('es', 'CO')],
        home: BlocProvider<AccountBloc>.value(
          value: mockAccountBloc,
          child: AccountDetailsScreen(account: tAccount),
        ),
      ),
    );
    debugPrint('TEST: WIDGET PUMPED');

    // 2. Buscar el botón de Eliminar
    final deleteFinder = find.byIcon(Icons.delete);
    expect(deleteFinder, findsOneWidget,
        reason: 'El botón de Eliminar debe estar visible');
    debugPrint('TEST: DELETE BUTTON FOUND');

    // 3. Tocar el botón Eliminar
    await tester.tap(deleteFinder);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1)); // Wait for dialog animation
    debugPrint('TEST: DIALOG SHOULD BE OPEN');

    // 4. Verificar el texto de advertencia
    expect(find.text('Eliminar Cuenta'), findsOneWidget);
    debugPrint('TEST: DIALOG TITLE FOUND');

    // 5. Buscar botón Eliminar del diálogo (Botón Rojo)
    // Usamos find.text para ser más genéricos
    final confirmFinder = find.text('Eliminar');
    // Debería haber 2: uno en el AppBar (posiblemente tooltip o hidden) y uno en el botón.
    // El del AppBar es un Icon, su tooltip es 'Eliminar Cuenta'.
    // El botón dice 'Eliminar'.
    // find.text busca texto visible.
    expect(confirmFinder, findsOneWidget);
    debugPrint('TEST: CONFIRM BUTTON FOUND');

    await tester.tap(confirmFinder);
    debugPrint('TEST: CONFIRM BUTTON TAPPED');
    await tester.pump();

    // 6. Verificar que se disparó el evento DeleteAccountEvent
    verify(() => mockAccountBloc.add(any(that: isA<DeleteAccountEvent>())))
        .called(1);
    debugPrint('TEST: EVENT VERIFIED');
  });
}
