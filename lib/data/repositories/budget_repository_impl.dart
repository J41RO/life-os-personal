import 'package:dartz/dartz.dart' hide Order;
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import '../../core/error/failures.dart';
import '../../domain/entities/financial_entities.dart';
import '../../domain/repositories/i_budget_repository.dart';
import '../datasources/local/database.dart';

class BudgetRepositoryImpl implements IBudgetRepository {
  final AppDatabase _db;

  BudgetRepositoryImpl(this._db);

  @override
  Future<Either<Failure, void>> setBudget(Budget budget) async {
    try {
      await _db
          .into(_db.budgets)
          .insertOnConflictUpdate(
            BudgetsCompanion.insert(
              id: budget.id,
              userId: budget.userId,
              categoryId: budget.categoryId,
              amountLimit: budget.amountLimit,
              period: budget.period.name,
            ),
          );

      // Crear el período actual si no existe
      await _ensureCurrentPeriodExists(budget);

      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure());
    }
  }

  @override
  Future<Either<Failure, List<Budget>>> getBudgets(String userId) async {
    try {
      final results = await (_db.select(
        _db.budgets,
      )..where((b) => b.userId.equals(userId))).get();

      return Right(
        results
            .map(
              (b) => Budget(
                id: b.id,
                userId: b.userId,
                categoryId: b.categoryId,
                amountLimit: b.amountLimit,
                period: BudgetPeriod.values.firstWhere(
                  (p) => p.name == b.period,
                  orElse: () => BudgetPeriod.monthly,
                ),
              ),
            )
            .toList(),
      );
    } catch (e) {
      return Left(CacheFailure());
    }
  }

  @override
  Future<Either<Failure, void>> deleteBudget(String budgetId) async {
    try {
      // Eliminar historial asociado
      await (_db.delete(
        _db.budgetPeriodHistories,
      )..where((h) => h.budgetId.equals(budgetId))).go();

      // Eliminar presupuesto
      await (_db.delete(_db.budgets)..where((b) => b.id.equals(budgetId))).go();

      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure());
    }
  }

  @override
  Future<Either<Failure, double>> getActualExpenseForCategory(
    String userId,
    String categoryId,
    DateTime startDate,
    DateTime endDate,
  ) async {
    try {
      // Obtener subcategorías
      final subCats = await (_db.select(
        _db.categories,
      )..where((c) => c.parentId.equals(categoryId))).get();
      final allCategoryIds = [categoryId, ...subCats.map((sc) => sc.id)];

      // Sumar transacciones
      final amountSum = _db.transactions.amount.sum();
      final query = _db.selectOnly(_db.transactions)
        ..addColumns([amountSum])
        ..where(_db.transactions.userId.equals(userId))
        ..where(_db.transactions.categoryId.isIn(allCategoryIds))
        ..where(_db.transactions.type.equals(TransactionType.expense.name))
        ..where(_db.transactions.date.isBiggerOrEqualValue(startDate))
        ..where(_db.transactions.date.isSmallerOrEqualValue(endDate));

      final result = await query.getSingle();
      return Right(result.read(amountSum) ?? 0.0);
    } catch (e) {
      return Left(CacheFailure());
    }
  }

  @override
  Future<Either<Failure, void>> savePeriodHistory(
    BudgetPeriodHistory history,
  ) async {
    try {
      await _db
          .into(_db.budgetPeriodHistories)
          .insertOnConflictUpdate(
            BudgetPeriodHistoriesCompanion.insert(
              id: history.id,
              budgetId: history.budgetId,
              categoryId: history.categoryId,
              userId: history.userId,
              periodStart: history.periodStart,
              periodEnd: history.periodEnd,
              plannedLimit: history.plannedLimit,
              actualSpent: Value(history.actualSpent),
              periodType: history.periodType.name,
              isClosed: Value(history.isClosed),
            ),
          );
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure());
    }
  }

  @override
  Future<Either<Failure, List<BudgetPeriodHistory>>> getPeriodHistory(
    String budgetId, {
    int limit = 12,
  }) async {
    try {
      final results =
          await (_db.select(_db.budgetPeriodHistories)
                ..where((h) => h.budgetId.equals(budgetId))
                ..orderBy([(h) => OrderingTerm.desc(h.periodStart)])
                ..limit(limit))
              .get();

      return Right(
        results
            .map(
              (h) => BudgetPeriodHistory(
                id: h.id,
                budgetId: h.budgetId,
                categoryId: h.categoryId,
                userId: h.userId,
                periodStart: h.periodStart,
                periodEnd: h.periodEnd,
                plannedLimit: h.plannedLimit,
                actualSpent: h.actualSpent,
                periodType: BudgetPeriod.values.firstWhere(
                  (p) => p.name == h.periodType,
                  orElse: () => BudgetPeriod.monthly,
                ),
                isClosed: h.isClosed,
              ),
            )
            .toList(),
      );
    } catch (e) {
      return Left(CacheFailure());
    }
  }

  @override
  Future<Either<Failure, BudgetPeriodHistory?>> getCurrentPeriodHistory(
    String budgetId,
  ) async {
    try {
      final result =
          await (_db.select(_db.budgetPeriodHistories)
                ..where((h) => h.budgetId.equals(budgetId))
                ..where((h) => h.isClosed.equals(false))
                ..orderBy([(h) => OrderingTerm.desc(h.periodStart)])
                ..limit(1))
              .getSingleOrNull();

      if (result == null) return const Right(null);

      return Right(
        BudgetPeriodHistory(
          id: result.id,
          budgetId: result.budgetId,
          categoryId: result.categoryId,
          userId: result.userId,
          periodStart: result.periodStart,
          periodEnd: result.periodEnd,
          plannedLimit: result.plannedLimit,
          actualSpent: result.actualSpent,
          periodType: BudgetPeriod.values.firstWhere(
            (p) => p.name == result.periodType,
            orElse: () => BudgetPeriod.monthly,
          ),
          isClosed: result.isClosed,
        ),
      );
    } catch (e) {
      return Left(CacheFailure());
    }
  }

  @override
  Future<Either<Failure, void>> closePeriodAndCreateNew(String budgetId) async {
    try {
      // Obtener el presupuesto
      final budgetResult = await (_db.select(
        _db.budgets,
      )..where((b) => b.id.equals(budgetId))).getSingleOrNull();

      if (budgetResult == null) {
        return Left(CacheFailure());
      }

      final budget = Budget(
        id: budgetResult.id,
        userId: budgetResult.userId,
        categoryId: budgetResult.categoryId,
        amountLimit: budgetResult.amountLimit,
        period: BudgetPeriod.values.firstWhere(
          (p) => p.name == budgetResult.period,
          orElse: () => BudgetPeriod.monthly,
        ),
      );

      // Cerrar el período actual
      await (_db.update(_db.budgetPeriodHistories)
            ..where((h) => h.budgetId.equals(budgetId))
            ..where((h) => h.isClosed.equals(false)))
          .write(const BudgetPeriodHistoriesCompanion(isClosed: Value(true)));

      // Crear nuevo período
      await _ensureCurrentPeriodExists(budget);

      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure());
    }
  }

  @override
  Future<Either<Failure, List<BudgetPeriodHistory>>> generateHistoricalPeriods(
    String budgetId,
  ) async {
    try {
      // 1. Obtener el presupuesto para saber categoría y user
      final budgetRow = await (_db.select(
        _db.budgets,
      )..where((b) => b.id.equals(budgetId))).getSingleOrNull();

      if (budgetRow == null) return Left(CacheFailure());

      final budget = Budget(
        id: budgetRow.id,
        userId: budgetRow.userId,
        categoryId: budgetRow.categoryId,
        amountLimit: budgetRow.amountLimit,
        period: BudgetPeriod.values.firstWhere(
          (p) => p.name == budgetRow.period,
          orElse: () => BudgetPeriod.monthly,
        ),
      );

      final now = DateTime.now();
      final List<BudgetPeriodHistory> generatedPeriods = [];

      // 2. Iterar hacia atrás (ej. 6 períodos)
      for (int i = 1; i <= 6; i++) {
        DateTime start, end;

        if (budget.period == BudgetPeriod.weekly) {
          // Retroceder i semanas
          final currentWeekStart = now.subtract(
            Duration(days: now.weekday - 1),
          );
          start = currentWeekStart.subtract(Duration(days: 7 * i));
          start = DateTime(
            start.year,
            start.month,
            start.day,
          ); // Inicio del día
          end = start.add(
            const Duration(days: 6, hours: 23, minutes: 59, seconds: 59),
          );
        } else {
          // Retroceder i meses
          // Mes actual: DateTime(now.year, now.month)
          // Mes anterior: month - i
          // Lógica segura de fechas
          final targetDate = DateTime(now.year, now.month - i, 1);
          start = targetDate;
          end = DateTime(targetDate.year, targetDate.month + 1, 0, 23, 59, 59);
        }

        // 3. Verificar si ya existe
        final existing =
            await (_db.select(_db.budgetPeriodHistories)
                  ..where((h) => h.budgetId.equals(budgetId))
                  ..where((h) => h.periodStart.equals(start)))
                .getSingleOrNull();

        if (existing == null) {
          // 4. Calcular gasto real de ese período
          final expenseEither = await getActualExpenseForCategory(
            budget.userId,
            budget.categoryId,
            start,
            end,
          );

          final spent = expenseEither.fold((_) => 0.0, (val) => val);

          // Solo guardar si hubo gasto o si queremos llenar huecos (mejor llenar huecos para gráficas)
          // Usamos un ID nuevo
          final newId = const Uuid().v4();
          final historyEntry = BudgetPeriodHistoriesCompanion.insert(
            id: newId,
            budgetId: budget.id,
            categoryId: budget.categoryId,
            userId: budget.userId,
            periodStart: start,
            periodEnd: end,
            plannedLimit:
                budget.amountLimit, // Asumimos límite actual para el pasado
            actualSpent: Value(spent),
            periodType: budget.period.name,
            isClosed: const Value(true), // Nace cerrado
          );

          await _db.into(_db.budgetPeriodHistories).insert(historyEntry);

          generatedPeriods.add(
            BudgetPeriodHistory(
              id: newId,
              budgetId: budget.id,
              categoryId: budget.categoryId,
              userId: budget.userId,
              periodStart: start,
              periodEnd: end,
              plannedLimit: budget.amountLimit,
              actualSpent: spent,
              periodType: budget.period,
              isClosed: true,
            ),
          );
        }
      }

      return Right(generatedPeriods);
    } catch (e) {
      return Left(DatabaseFailure());
    }
  }

  @override
  Future<Either<Failure, void>> closeExpiredPeriodsAndEnsureCurrent(
    Budget budget,
  ) async {
    try {
      final now = DateTime.now();

      // Obtener todos los períodos NO cerrados de este presupuesto
      final openPeriods =
          await (_db.select(_db.budgetPeriodHistories)
                ..where((h) => h.budgetId.equals(budget.id))
                ..where((h) => h.isClosed.equals(false)))
              .get();

      for (final period in openPeriods) {
        // Verificar si el período ya venció (periodEnd < ahora)
        // Usamos el inicio del día actual para comparar correctamente
        final todayStart = DateTime(now.year, now.month, now.day);
        if (period.periodEnd.isBefore(todayStart)) {
          // Calcular el gasto real del período antes de cerrarlo
          final expenseResult = await getActualExpenseForCategory(
            budget.userId,
            budget.categoryId,
            period.periodStart,
            period.periodEnd,
          );
          final actualSpent = expenseResult.fold((_) => 0.0, (e) => e);

          // Actualizar el gasto real y cerrar el período
          await (_db.update(
            _db.budgetPeriodHistories,
          )..where((h) => h.id.equals(period.id))).write(
            BudgetPeriodHistoriesCompanion(
              actualSpent: Value(actualSpent),
              isClosed: const Value(true),
            ),
          );
        }
      }

      // Asegurar que existe el período actual
      await _ensureCurrentPeriodExists(budget);

      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure());
    }
  }

  @override
  Future<Either<Failure, List<Transaction>>> getBudgetTransactions(
    Budget budget,
    DateTime startDate,
    DateTime endDate,
  ) async {
    try {
      // Obtener la categoría principal y todas sus subcategorías
      final subCats = await (_db.select(
        _db.categories,
      )..where((c) => c.parentId.equals(budget.categoryId))).get();
      final allCategoryIds = [budget.categoryId, ...subCats.map((sc) => sc.id)];

      // Obtener transacciones de tipo gasto para estas categorías en el período
      final results =
          await (_db.select(_db.transactions)
                ..where((t) => t.userId.equals(budget.userId))
                ..where((t) => t.categoryId.isIn(allCategoryIds))
                ..where((t) => t.type.equals(TransactionType.expense.name))
                ..where((t) => t.date.isBiggerOrEqualValue(startDate))
                ..where((t) => t.date.isSmallerOrEqualValue(endDate))
                ..orderBy([(t) => OrderingTerm.desc(t.date)]))
              .get();

      return Right(
        results
            .map(
              (t) => Transaction(
                id: t.id,
                userId: t.userId,
                accountId: t.accountId,
                amount: t.amount,
                type: TransactionType.expense,
                categoryId: t.categoryId,
                date: t.date,
                note: t.note,
                toAccountId: t.toAccountId,
              ),
            )
            .toList(),
      );
    } catch (e) {
      return Left(CacheFailure());
    }
  }

  Future<void> _ensureCurrentPeriodExists(Budget budget) async {
    final now = DateTime.now();
    DateTime periodStart;
    DateTime periodEnd;

    if (budget.period == BudgetPeriod.weekly) {
      final daysToSubtract = now.weekday - 1;
      periodStart = DateTime(now.year, now.month, now.day - daysToSubtract);
      periodEnd = periodStart.add(
        const Duration(days: 6, hours: 23, minutes: 59, seconds: 59),
      );
    } else {
      periodStart = DateTime(now.year, now.month, 1);
      periodEnd = DateTime(now.year, now.month + 1, 0, 23, 59, 59);
    }

    // Verificar si ya existe un período activo para estas fechas
    final existing =
        await (_db.select(_db.budgetPeriodHistories)
              ..where((h) => h.budgetId.equals(budget.id))
              ..where((h) => h.periodStart.equals(periodStart)))
            .getSingleOrNull();

    if (existing == null) {
      // Obtener gasto actual
      final expenseResult = await getActualExpenseForCategory(
        budget.userId,
        budget.categoryId,
        periodStart,
        now,
      );
      final actualSpent = expenseResult.fold((_) => 0.0, (e) => e);

      // Crear nuevo período
      await _db
          .into(_db.budgetPeriodHistories)
          .insert(
            BudgetPeriodHistoriesCompanion.insert(
              id: const Uuid().v4(),
              budgetId: budget.id,
              categoryId: budget.categoryId,
              userId: budget.userId,
              periodStart: periodStart,
              periodEnd: periodEnd,
              plannedLimit: budget.amountLimit,
              actualSpent: Value(actualSpent),
              periodType: budget.period.name,
              isClosed: const Value(false),
            ),
          );
    }
  }
}
