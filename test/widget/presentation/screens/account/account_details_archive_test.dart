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

  testWidgets('Debe mostrar botón Archivar y abrir diálogo de confirmación',
      (WidgetTester tester) async {
    // Setup Bloc Stub
    when(() => mockAccountBloc.state).thenReturn(const AccountInitial());
    when(() => mockAccountBloc.stream)
        .thenAnswer((_) => Stream.value(const AccountInitial()));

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

    // 2. Buscar el botón de Archivar (por Icono, ya que es IconButton)
    final archiveFinder = find.byIcon(Icons.archive);
    final deleteFinder = find.byIcon(Icons.delete);

    expect(archiveFinder, findsOneWidget,
        reason: 'El botón de Archivar debe estar visible en el AppBar');
    expect(deleteFinder, findsOneWidget,
        reason: 'El botón de Eliminar debe seguir existiendo');

    // 3. Tocar el botón Archivar
    await tester.tap(archiveFinder);
    await tester.pumpAndSettle(); // Rebuild for dialog animation

    // 4. Verificar que sale el Diálogo Explicativo
    expect(find.text('¿Archivar cuenta?'), findsOneWidget);
    expect(find.textContaining('historial de transacciones SE MANTENDRÁ'), findsOneWidget);

    // 5. Simular confirmar acción en el diálogo
    await tester.tap(find.text('Sí, Archivar'));

    // 6. Verificar que se disparó el evento al BLoC
    verify(() => mockAccountBloc.add(const DeactivateAccountEvent(1)))
        .called(1);
  });
}
