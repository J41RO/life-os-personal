import 'package:sqflite/sqflite.dart';
import '../models/budget_model.dart';
import 'local/database_helper.dart';

/// Local data source for managing budget data in the SQLite database.
abstract class BudgetLocalDataSource {
  /// Creates a new budget in the database.
  Future<BudgetModel> createBudget(BudgetModel budget);

  /// Retrieves a list of budgets for a specific month.
  Future<List<BudgetModel>> getMonthlyBudgets(int userId, int year, int month);

  /// Retrieves a specific budget by category.
  Future<BudgetModel?> getBudgetByCategory(
    int userId,
    int categoryId,
    int year,
    int month,
  );

  /// Updates an existing budget.
  Future<BudgetModel> updateBudget(BudgetModel budget);

  /// Deletes a budget by its ID.
  Future<void> deleteBudget(int budgetId);

  /// Calculates the budget summary for a given month.
  Future<Map<String, double>> calculateBudgetSummary(
    int userId,
    int year,
    int month,
  );
}

/// Implementation of [BudgetLocalDataSource].
class BudgetLocalDataSourceImpl implements BudgetLocalDataSource {
  /// The database helper for accessing the SQLite database.
  final DatabaseHelper databaseHelper;

  /// Creates a [BudgetLocalDataSourceImpl].
  BudgetLocalDataSourceImpl({required this.databaseHelper});

  @override
  Future<BudgetModel> createBudget(BudgetModel budget) async {
    final db = await databaseHelper.database;

    final id = await db.insert(
      'budgets',
      budget.toJson(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );

    return budget.copyWith(id: id);
  }

  @override
  Future<List<BudgetModel>> getMonthlyBudgets(
    int userId,
    int year,
    int month,
  ) async {
    final db = await databaseHelper.database;

    // Join with categories and calculate spent from transactions
    final List<Map<String, dynamic>> maps = await db.rawQuery('''
      SELECT 
        b.*,
        c.name as category_name,
        c.icon as category_icon,
        c.color as category_color,
        c.type as category_type,
        c.parent_id as category_parent_id,
        c.is_active as category_is_active,
        COALESCE(
          (SELECT SUM(amount) 
           FROM transactions 
           WHERE (category_id = b.category_id OR category_id IN (SELECT id FROM categories WHERE parent_id = b.category_id))
           AND user_id = b.user_id
           AND strftime('%Y', transaction_date) = CAST(b.year AS TEXT)
           AND strftime('%m', transaction_date) = printf('%02d', b.month)
           AND type = 'expense'
          ), 0
        ) as spent
      FROM budgets b
      LEFT JOIN categories c ON b.category_id = c.id
      WHERE b.user_id = ? AND b.year = ? AND b.month = ?
      ORDER BY spent / b.amount DESC, c.name ASC
    ''', [userId, year, month]);

    return maps.map((map) => BudgetModel.fromJson(map)).toList();
  }

  @override
  Future<BudgetModel?> getBudgetByCategory(
    int userId,
    int categoryId,
    int year,
    int month,
  ) async {
    final db = await databaseHelper.database;

    final List<Map<String, dynamic>> maps = await db.query(
      'budgets',
      where: 'user_id = ? AND category_id = ? AND year = ? AND month = ?',
      whereArgs: [userId, categoryId, year, month],
    );

    if (maps.isEmpty) return null;

    return BudgetModel.fromJson(maps.first);
  }

  @override
  Future<BudgetModel> updateBudget(BudgetModel budget) async {
    final db = await databaseHelper.database;

    await db.update(
      'budgets',
      budget.toJson(),
      where: 'id = ?',
      whereArgs: [budget.id],
    );

    return budget;
  }

  @override
  Future<void> deleteBudget(int budgetId) async {
    final db = await databaseHelper.database;

    await db.delete(
      'budgets',
      where: 'id = ?',
      whereArgs: [budgetId],
    );
  }

  @override
  Future<Map<String, double>> calculateBudgetSummary(
    int userId,
    int year,
    int month,
  ) async {
    final db = await databaseHelper.database;

    final result = await db.rawQuery('''
      SELECT 
        COALESCE(SUM(b.amount), 0) as total_budgeted,
        COALESCE(
          (SELECT SUM(t.amount) 
           FROM transactions t
           WHERE t.user_id = ?
           AND strftime('%Y', t.transaction_date) = CAST(? AS TEXT)
           AND strftime('%m', t.transaction_date) = printf('%02d', ?)
           AND t.type = 'expense'
          ), 0
        ) as total_spent
      FROM budgets b
      WHERE b.user_id = ? AND b.year = ? AND b.month = ?
    ''', [userId, year, month, userId, year, month]);

    final data = result.first;
    return {
      'totalBudgeted': (data['total_budgeted'] as num).toDouble(),
      'totalSpent': (data['total_spent'] as num).toDouble(),
    };
  }
}
