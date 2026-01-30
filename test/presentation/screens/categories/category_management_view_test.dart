import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:life_os_finance/presentation/screens/categories/category_management_view.dart';
import 'package:life_os_finance/presentation/bloc/category/category_bloc.dart';
import 'package:life_os_finance/presentation/bloc/auth/auth_bloc.dart';
import 'package:life_os_finance/domain/entities/financial_entities.dart';
import 'package:life_os_finance/domain/entities/user_profile.dart';

class MockCategoryBloc extends MockBloc<CategoryEvent, CategoryState>
    implements CategoryBloc {}

class MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

void main() {
  late MockCategoryBloc mockCategoryBloc;
  late MockAuthBloc mockAuthBloc;

  setUp(() {
    mockCategoryBloc = MockCategoryBloc();
    mockAuthBloc = MockAuthBloc();

    // Default auth state
    when(() => mockAuthBloc.state).thenReturn(
      const Authenticated(
        UserProfile(
          id: '1',
          name: 'Test',
          email: 'test@test.com',
          currency: 'USD',
          privacyLevel: PrivacyLevel.private,
        ),
      ),
    );
  });

  Widget createWidgetUnderTest() {
    return MultiBlocProvider(
      providers: [
        BlocProvider<CategoryBloc>.value(value: mockCategoryBloc),
        BlocProvider<AuthBloc>.value(value: mockAuthBloc),
      ],
      child: const MaterialApp(home: CategoryManagementView()),
    );
  }

  testWidgets(
    'should render category list with Spanish labels and edit buttons',
    (WidgetTester tester) async {
      // arrange
      final tCategories = [
        Category(
          id: '1',
          userId: '1',
          name: 'Vivienda',
          type: CategoryType.expense,
          iconCode: 'home',
          colorHex: '#FF0000',
          subCategories: [
            Category(
              id: '1.1',
              userId: '1',
              name: 'Alquiler',
              type: CategoryType.expense,
              iconCode: 'key',
              colorHex: '#FF0000',
              parentId: '1',
            ),
          ],
        ),
      ];

      when(
        () => mockCategoryBloc.state,
      ).thenReturn(CategoryLoaded(tCategories));

      // act
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pump();

      // assert
      expect(find.text('Gestionar Categorías'), findsOneWidget);
      expect(find.text('Egresos'), findsOneWidget);
      expect(find.text('Ingresos'), findsOneWidget);

      // Verificar que la categoría principal se muestra
      expect(find.text('Vivienda'), findsOneWidget);

      // Verificar presencia de botones de edición y agregar subcategoría en la fila
      expect(find.byIcon(Icons.edit), findsWidgets);
      expect(find.byIcon(Icons.add_circle_outline), findsWidgets);

      // Expandir la categoría
      await tester.tap(find.text('Vivienda'));
      await tester.pumpAndSettle();

      // Verificar que la subcategoría se muestra
      expect(find.text('Alquiler'), findsOneWidget);
    },
  );

  testWidgets('should show empty state message in Spanish when no categories', (
    WidgetTester tester,
  ) async {
    // arrange
    when(() => mockCategoryBloc.state).thenReturn(const CategoryLoaded([]));

    // act
    await tester.pumpWidget(createWidgetUnderTest());
    await tester.pump();

    // assert
    expect(find.text('No hay categorías'), findsWidgets);
  });
}
