import 'package:dartz/dartz.dart';
import '../../../core/errors/failures.dart';
import '../../entities/budget_entity.dart';
import '../../repositories/budget_repository.dart';

class CopyBudgetsFromPreviousMonthUseCase {
  final BudgetRepository repository;

  CopyBudgetsFromPreviousMonthUseCase(this.repository);

  Future<Either<Failure, List<BudgetEntity>>> call(
      CopyBudgetsParams params) async {
    // 1. Calcular mes y año anterior
    int previousMonth = params.targetMonth - 1;
    int previousYear = params.targetYear;

    if (previousMonth == 0) {
      previousMonth = 12;
      previousYear = params.targetYear - 1;
    }

    // 2. Obtener presupuestos del mes anterior
    final previousBudgetsResult = await repository.getMonthlyBudgets(
      userId: params.userId,
      year: previousYear,
      month: previousMonth,
    );

    return previousBudgetsResult.fold(
      (failure) => Left(failure),
      (previousBudgets) async {
        if (previousBudgets.isEmpty) {
          // No hay nada que copiar
          return const Right([]);
        }

        final List<BudgetEntity> createdBudgets = [];

        // 3. Crear presupuestos para el mes objetivo
        for (var sourceBudget in previousBudgets) {
          // Verificar si ya existe un presupuesto para esta categoría en el mes destino
          // Esto evita duplicados si el usuario corre la acción dos veces
          final existingBudgetResult = await repository.getBudgetByCategory(
            userId: params.userId,
            categoryId: sourceBudget.categoryId,
            year: params.targetYear,
            month: params.targetMonth,
          );

          final budgetExists =
              existingBudgetResult.fold((l) => false, (r) => r != null);

          if (!budgetExists) {
            // Crear el nuevo presupuesto
            final newBudget = BudgetEntity(
              userId: params.userId,
              categoryId: sourceBudget.categoryId,
              amount: sourceBudget.amount,
              month: params.targetMonth,
              year: params.targetYear,
              createdAt: DateTime.now(),
              updatedAt: DateTime.now(),
              // NOTA: No copiamos rolloverAmount, se debe recalcular normalmente o empezar en 0
              // El rollover se calcula dinámicamente o se establece por lógica separada.
              // Para una copia simple, asumimos rollover 0 o dejamos que el sistema lo calcule luego.
              // Asumimos 0 inicial.
              rolloverAmount: 0.0,
            );

            final createResult = await repository.createBudget(newBudget);

            createResult.map((b) => createdBudgets.add(b));
          }
        }

        return Right(createdBudgets);
      },
    );
  }
}

class CopyBudgetsParams {
  final int userId;
  final int targetYear;
  final int targetMonth;

  const CopyBudgetsParams({
    required this.userId,
    required this.targetYear,
    required this.targetMonth,
  });
}
