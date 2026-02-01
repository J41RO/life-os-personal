import 'package:life_os_finance/domain/entities/user_profile.dart';
import 'package:life_os_finance/domain/entities/financial_entities.dart';

abstract class IUserLocalDataSource {
  /// Obtiene el usuario cacheado en la DB local.
  /// Throws [CacheException] si no existe.
  Future<UserProfile> getUser();

  /// Guarda o actualiza el usuario en la DB local.
  Future<void> cacheUser(UserProfile user);

  /// Obtiene el resumen financiero agregado (Cuentas + Activos - Pasivos).
  Future<FinancialSummary?> getFinancialSummary();

  /// Guarda un nuevo activo financiero.
  Future<void> saveAsset(Asset asset, String userId);

  /// Obtiene la lista de todos los activos (bienes) del usuario.
  Future<List<Asset>> getAssets(String userId);

  /// Elimina un activo por su ID.
  Future<void> deleteAsset(String id);

  /// Guarda una nueva cuenta financiera.
  Future<void> saveLiability(Liability liability, String userId);
  Future<List<Liability>> getLiabilities(String userId);
  Future<void> deleteLiability(String id);
  Future<void> updateLiabilityBalance(String id, double newBalance);

  Future<void> saveAccount(Account account, String userId);

  /// Borra todos los datos de la base de datos local.
  Future<void> deleteAllData();

  /// Pobla las categorías por defecto.
  Future<void> seedDefaultCategories(String userId);

  /// Obtiene las categorías de un tipo específico.
  Future<List<Category>> getCategories(String userId, CategoryType type);

  /// Guarda o actualiza una categoría.
  Future<void> saveCategory(Category category);

  /// Elimina una categoría por ID.
  Future<void> deleteCategory(String id);

  /// Actualiza el saldo de una cuenta.
  Future<void> updateAccountBalance(String accountId, double newBalance);

  /// Guarda una transacción.
  Future<void> saveTransaction(Transaction transaction);

  /// Obtiene transacciones filtradas.
  /// Si se proporciona [categoryIds], filtra por múltiples categorías (útil para presupuestos con subcategorías).
  Future<List<Transaction>> getTransactions({
    String? userId,
    DateTime? startDate,
    DateTime? endDate,
    String? accountId,
    String? categoryId,
    List<String>? categoryIds,
  });

  /// Elimina una transacción.
  Future<void> deleteTransaction(String id);

  /// Guarda o actualiza un presupuesto.
  Future<void> saveBudget(Budget budget);

  /// Obtiene los presupuestos de un usuario.
  Future<List<Budget>> getBudgets(String userId);

  /// Elimina un presupuesto.
  Future<void> deleteBudget(String id);

  /// Obtiene el gasto acumulado para una categoría en un rango de fechas.
  Future<double> getActualExpenseForCategory(
    String userId,
    String categoryId,
    DateTime startDate,
    DateTime endDate,
  );
}
