import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../repositories/i_user_repository.dart';
import '../repositories/i_transaction_repository.dart';
import '../entities/emergency_fund_status.dart';
import '../entities/financial_entities.dart';

class GetEmergencyFundStatusUseCase {
  final IUserRepository userRepository;
  final ITransactionRepository transactionRepository;

  GetEmergencyFundStatusUseCase({
    required this.userRepository,
    required this.transactionRepository,
  });

  Future<Either<Failure, EmergencyFundStatus>> call() async {
    try {
      final summaryResult = await userRepository.getFinancialSummary();
      if (summaryResult.isLeft()) {
        return summaryResult.fold((f) => Left(f), (_) => throw Exception());
      }
      final summary = summaryResult.getOrElse(() => throw Exception());

      final endDate = DateTime.now();
      final startDate = endDate.subtract(const Duration(days: 90));

      final transactionsResult = await transactionRepository.getTransactions(
        startDate: startDate,
        endDate: endDate,
      );

      if (transactionsResult.isLeft()) {
        return transactionsResult.fold(
          (f) => Left(f),
          (_) => throw Exception(),
        );
      }
      final transactions = transactionsResult.getOrElse(() => []);

      // 1. Discovery Phase Check (Needs 90 days of data)
      bool isDiscoveryPhase = false;
      if (transactions.isNotEmpty) {
        final oldestDate = transactions
            .map((t) => t.date)
            .reduce((a, b) => a.isBefore(b) ? a : b);
        final daysOfData = endDate.difference(oldestDate).inDays;
        if (daysOfData < 90) {
          isDiscoveryPhase = true;
        }
      } else {
        isDiscoveryPhase = true;
      }

      final totalExpenses = transactions
          .where((t) => t.type == TransactionType.expense)
          .fold(0.0, (sum, t) => sum + t.amount);

      final monthlyAverage = totalExpenses / 3.0;

      if (monthlyAverage <= 0) {
        return Right(
          EmergencyFundStatus(
            currentCoverageMonths: 0,
            targetMonths: 6,
            monthlyAverageSpent: 0,
            amountNeededForTarget: 0,
            liquidAssets: summary.availableBalance,
            levelName: "Analizando",
            isDiscoveryPhase: true,
            advice:
                "Empieza a registrar tus gastos para calcular tu escudo financiero.",
          ),
        );
      }

      final coverage = summary.availableBalance / monthlyAverage;

      // 2. Intelligent Target Logic
      double targetMonths = 1.0;
      String? advice;
      String levelName = "Semilla";

      if (summary.totalLiabilities > 0) {
        targetMonths = 1.0;
        advice =
            "Prioridad: Tienes deudas activas. Logra 1 mes de fondo y luego ataca tus deudas.";
        levelName = "Bajo Carga";
      } else {
        if (coverage < 1.0) {
          targetMonths = 1.0;
          levelName = "Semilla";
          advice = "Tu primer gran paso: Lograr 1 mes de tranquilidad.";
        } else if (coverage < 3.0) {
          targetMonths = 3.0;
          levelName = "Superviviente";
          advice = "¡Buen avance! Vamos por los 3 meses de seguridad total.";
        } else if (coverage < 6.0) {
          targetMonths = 6.0;
          levelName = "Sólido";
          advice = "Vas por excelente camino. 6 meses es el estándar de oro.";
        } else {
          targetMonths = 12.0;
          levelName = "Invulnerable";
          advice = "Nivel Maestro. 12 meses te dan libertad absoluta.";
        }
      }

      // 3. Discovery Phase Overrides
      if (isDiscoveryPhase) {
        advice =
            "Analizando tus hábitos... Sigue registrando gastos para proyecciones precisas.";
        // In discovery, we don't want to show "Missing" or specific targets yet
        // Setting target equal to coverage hides the "Missing" logic in the UI
        targetMonths = coverage > 0 ? coverage : 1.0;
      }

      final neededForTarget =
          (targetMonths * monthlyAverage) - summary.availableBalance;

      return Right(
        EmergencyFundStatus(
          currentCoverageMonths: coverage,
          targetMonths: targetMonths,
          monthlyAverageSpent: monthlyAverage,
          liquidAssets: summary.availableBalance,
          amountNeededForTarget: !isDiscoveryPhase && neededForTarget > 0
              ? neededForTarget
              : 0.0,
          advice: advice,
          levelName: isDiscoveryPhase ? "Aprendizaje" : levelName,
          isDiscoveryPhase: isDiscoveryPhase,
        ),
      );
    } catch (e) {
      return Left(DatabaseFailure());
    }
  }
}
