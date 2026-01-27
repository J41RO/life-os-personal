import 'package:dartz/dartz.dart';
import '../../../core/errors/failures.dart';
import '../../repositories/budget_repository.dart';

class CalculateRolloverUseCase {
  final BudgetRepository repository;

  CalculateRolloverUseCase(this.repository);

  // Calcula el rollover para el mes ACTUAL basándose en el mes ANTERIOR.
  // Si estamos en Febrero, buscamos el presupuesto de Enero.
  // Rollover = (Presupuesto Enero + Rollover Enero) - Gastado Enero.
  Future<Either<Failure, double>> call({
    required int userId,
    required int categoryId,
    required int month, // Mes actual (donde queremos APLICAR el rollover)
    required int year,
  }) async {
    // 1. Determinar mes anterior
    int prevMonth = month - 1;
    int prevYear = year;
    if (prevMonth == 0) {
      prevMonth = 12;
      prevYear = year - 1;
    }

    // 2. Obtener presupuesto del mes anterior
    final result = await repository.getBudgetByCategory(
      userId: userId,
      categoryId: categoryId,
      month: prevMonth,
      year: prevYear,
    );

    return result.fold(
      (failure) => Left(failure),
      (prevBudget) {
        if (prevBudget == null) {
          // No hubo presupuesto el mes pasado -> No hay rollover
          return const Right(0.0);
        }

        // 3. Calcular remanente
        // Remaining ya incluye (amount + rollover) - spent en la entidad
        final rollover = prevBudget.remaining;

        // Opcional: Podríamos limitar que no sea negativo si es regla de negocio
        // if (rollover < 0) return Right(0.0);

        return Right(rollover);
      },
    );
  }
}
