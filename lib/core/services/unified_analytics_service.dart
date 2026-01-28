import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/usecases/account/get_total_balance_usecase.dart';
import '../../domain/usecases/account/get_user_accounts_usecase.dart';
import '../../domain/usecases/transaction/calculate_monthly_expenses_usecase.dart';
import '../../domain/usecases/transaction/calculate_monthly_income_usecase.dart';
import '../../features/monitoring/domain/repositories/device_repository.dart';
import '../../domain/repositories/user_repository.dart';

class UnifiedAnalyticsService {
  final SharedPreferences sharedPreferences;
  final GetTotalBalanceUseCase getTotalBalanceUseCase;
  final DeviceRepository deviceRepository;
  final UserRepository userRepository;
  final GetUserAccountsUseCase getUserAccountsUseCase;
  final CalculateMonthlyExpensesUseCase calculateMonthlyExpensesUseCase;
  final CalculateMonthlyIncomeUseCase calculateMonthlyIncomeUseCase;

  UnifiedAnalyticsService({
    required this.sharedPreferences,
    required this.getTotalBalanceUseCase,
    required this.deviceRepository,
    required this.userRepository,
    required this.getUserAccountsUseCase,
    required this.calculateMonthlyExpensesUseCase,
    required this.calculateMonthlyIncomeUseCase,
  });

  /// Sincroniza las métricas actuales con el Admin Panel.
  Future<void> syncMetrics() async {
    // 1. Obtener Datos del Usuario Real (Gmail/Nombre)
    // Nota: Email debe estar en UserEntity si se requiere en el futuro

    // 2. Calcular Nivel Financiero (Basado en Reglas de Negocio Reales)
    // final financialLevel = await _calculateFinancialLevel();

    // 3. Obtener Metadatos de Experiencia
    // final experienceLevel = sharedPreferences.getInt('user_experience_level') ?? 0;
    // final referralSource = sharedPreferences.getString('referral_source') ?? 'direct';

    // 4. Registrar en Backend con metadatos reales
    await deviceRepository.registerDevice();
  }

  // ignore: unused_element
  Future<int> _calculateFinancialLevel() async {
    // Definición de Niveles de Salud Financiera (Ecosistema MeStocker)
    // Este algoritmo calcula la arquitectura financiera del usuario localmente.
    // El Admin solo recibe el número final (0-10) preservando la privacidad total.

    int score = 0;
    const int userId = 1; // MVP: Asumimos User 1
    final now = DateTime.now();

    // 1. Obtener Cuentas para análisis de Debt vs Liquid vs Invest
    final accountsResult = await getUserAccountsUseCase(userId: userId);
    final userResult = await userRepository.getCurrentUser();

    // Moneda base del usuario para cálculos
    String baseCurrency = 'USD';
    userResult.fold((_) => null, (u) => baseCurrency = u?.currency ?? 'USD');

    // Categorización de Capital
    double liquidAssets = 0;
    double badDebt = 0;
    double investments = 0;
    double businessAssets = 0;
    int accountTypesCount = 0;
    Set<String> typesFound = {};

    accountsResult.fold(
      (failure) => null,
      (accounts) {
        for (var acc in accounts) {
          typesFound.add(acc.type);
          // Nota: Aquí se debería usar una tasa de cambio real para sumar,
          // pero para el score usamos el balance crudo como aproximación de "presencia"
          if (acc.type == 'savings' ||
              acc.type == 'bank' ||
              acc.type == 'cash') {
            if (acc.balance > 0) liquidAssets += acc.balance;
          } else if (acc.type == 'credit') {
            if (acc.balance < 0) badDebt += acc.balance.abs();
          } else if (acc.type == 'investment') {
            if (acc.balance > 0) investments += acc.balance;
          } else if (acc.type == 'asset') {
            if (acc.balance > 0) businessAssets += acc.balance;
          }
          // Si tiene activos o negocios (bienes)
          if (acc.name.toLowerCase().contains('casa') ||
              acc.name.toLowerCase().contains('carro') ||
              acc.name.toLowerCase().contains('negocio')) {
            businessAssets += acc.balance.abs();
          }
        }
      },
    );
    accountTypesCount = typesFound.length;

    // 2. Obtener Gastos Mensuales (Promedio)
    final expenseResult = await calculateMonthlyExpensesUseCase(
      userId: userId,
      year: now.year,
      month: now.month,
      targetCurrency: baseCurrency,
    );

    double monthlyExpenses = 1000; // Default conservador si no hay datos
    expenseResult.fold(
        (_) => null, (val) => monthlyExpenses = val > 0 ? val : 1000);

    // --- ALGORITMO DE SCORING (MAX 10) ---

    // Factor A: Ratio de Deuda (Max +2)
    if (badDebt == 0) {
      score += 2; // Sin deuda mala es un gran pilar
    } else if (badDebt < liquidAssets * 0.2) {
      score += 1; // Deuda controlada
    }

    // Factor B: Fondo de Emergencia (Max +3)
    double monthsOfCoverage = liquidAssets / monthlyExpenses;
    if (monthsOfCoverage >= 6) {
      score += 3; // Nivel de seguridad óptima
    } else if (monthsOfCoverage >= 3) {
      score += 2; // Estabilidad inicial
    } else if (monthsOfCoverage >= 1) {
      score += 1; // Supervivencia básica
    }

    // Factor C: Inversiones y Bienes (Max +3)
    if (investments > 0) score += 1;
    if (investments > liquidAssets) score += 1; // Mentalidad de inversionista
    if (businessAssets > 0 || accountTypesCount >= 4) {
      score += 1; // Diversificado / Bienes
    }

    // Factor D: Flujo de Caja (Max +2)
    final incomeResult = await calculateMonthlyIncomeUseCase(
      userId: userId,
      year: now.year,
      month: now.month,
      targetCurrency: baseCurrency,
    );

    incomeResult.fold((_) => null, (income) {
      if (income > monthlyExpenses) {
        score += 2; // Ahorro positivo
      } else if (income > 0) {
        score += 1; // Punto de equilibrio
      }
    });

    return score.clamp(0, 10);
  }
}
