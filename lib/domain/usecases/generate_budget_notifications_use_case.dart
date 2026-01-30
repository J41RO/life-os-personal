import 'package:dartz/dartz.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../../core/error/failures.dart';
import '../entities/financial_entities.dart';
import '../repositories/i_notification_repository.dart';
import '../repositories/i_category_repository.dart';
import 'get_budget_progress_use_case.dart';

class GenerateBudgetNotificationsUseCase {
  final INotificationRepository notificationRepository;
  final ICategoryRepository categoryRepository;

  GenerateBudgetNotificationsUseCase({
    required this.notificationRepository,
    required this.categoryRepository,
  });

  final _currencyFormat = NumberFormat.currency(
    symbol: '\$',
    decimalDigits: 0,
  );

  /// Genera notificaciones basadas en el estado de los presupuestos
  Future<Either<Failure, int>> call(
    String userId,
    List<BudgetProgress> progressList,
  ) async {
    int notificationsCreated = 0;

    // Obtener categorías para los nombres (expense ya que los presupuestos son de gastos)
    final categoriesResult = await categoryRepository.getCategories(CategoryType.expense);
    final categories = categoriesResult.fold(
      (_) => <Category>[],
      (cats) => cats,
    );

    for (final progress in progressList) {
      // Verificar si ya existe una notificación para este presupuesto hoy
      final existsResult = await notificationRepository.existsForEntityToday(
        userId,
        progress.budget.id,
        _getNotificationType(progress.healthStatus),
      );

      final alreadyNotified = existsResult.fold((_) => true, (exists) => exists);
      if (alreadyNotified) continue;

      // Solo generar notificaciones para warning y critical
      if (progress.healthStatus == BudgetHealthStatus.warning ||
          progress.healthStatus == BudgetHealthStatus.critical) {
        final categoryName = _getCategoryName(
          progress.budget.categoryId,
          categories,
        );

        final notification = _createNotification(
          userId: userId,
          progress: progress,
          categoryName: categoryName,
        );

        if (notification != null) {
          final createResult = await notificationRepository.createNotification(
            notification,
          );
          if (createResult.isRight()) {
            notificationsCreated++;
          }
        }
      }
    }

    return Right(notificationsCreated);
  }

  NotificationType _getNotificationType(BudgetHealthStatus status) {
    switch (status) {
      case BudgetHealthStatus.critical:
        return NotificationType.budgetExceeded;
      case BudgetHealthStatus.warning:
        return NotificationType.budgetWarning;
      default:
        return NotificationType.budgetOnTrack;
    }
  }

  String _getCategoryName(String categoryId, List<Category> categories) {
    for (final cat in categories) {
      if (cat.id == categoryId) return cat.name;
      for (final sub in cat.subCategories) {
        if (sub.id == categoryId) return sub.name;
      }
    }
    return 'Categoría';
  }

  AppNotification? _createNotification({
    required String userId,
    required BudgetProgress progress,
    required String categoryName,
  }) {
    final now = DateTime.now();
    String title;
    String message;
    NotificationType type;
    NotificationPriority priority;

    switch (progress.healthStatus) {
      case BudgetHealthStatus.critical:
        type = NotificationType.budgetExceeded;
        priority = NotificationPriority.critical;
        title = 'Presupuesto excedido';
        final diasText = progress.daysRemaining == 1 ? 'día' : 'días';
        message =
            'Has superado el límite de ${_currencyFormat.format(progress.budget.amountLimit)} '
            'en $categoryName. Quedan ${progress.daysRemaining} $diasText del período.';
        break;

      case BudgetHealthStatus.warning:
        type = NotificationType.budgetWarning;
        priority = NotificationPriority.high;
        title = 'Presupuesto en riesgo';

        if (progress.projectedOverspend > 0) {
          message =
              'A tu ritmo actual, gastarás ${_currencyFormat.format(progress.projectedExpense)} '
              'en $categoryName (límite: ${_currencyFormat.format(progress.budget.amountLimit)}). '
              'Considera reducir ${_currencyFormat.format(progress.dailyReductionNeeded)}/día.';
        } else {
          final percent = (progress.percentage * 100).toInt();
          message =
              'Has usado $percent% de tu presupuesto de $categoryName. '
              'Quedan ${progress.daysRemaining} días.';
        }
        break;

      default:
        return null;
    }

    return AppNotification(
      id: const Uuid().v4(),
      userId: userId,
      type: type,
      priority: priority,
      title: title,
      message: message,
      createdAt: now,
      isRead: false,
      actionRoute: '/budget',
      relatedEntityId: progress.budget.id,
      metadata: {
        'categoryId': progress.budget.categoryId,
        'categoryName': categoryName,
        'percentage': progress.percentage,
        'amountLimit': progress.budget.amountLimit,
        'actualExpense': progress.actualExpense,
      },
    );
  }
}
