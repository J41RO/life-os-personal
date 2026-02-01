enum AssetType { realEstate, vehicle, investment, jewelry, other }

extension AssetTypeExtension on AssetType {
  String get displayName {
    switch (this) {
      case AssetType.realEstate:
        return 'Inmueble';
      case AssetType.vehicle:
        return 'Vehículo';
      case AssetType.investment:
        return 'Inversión';
      case AssetType.jewelry:
        return 'Joyas/Joyería';
      case AssetType.other:
        return 'Otro';
    }
  }
}

enum LiabilityType { mortgage, creditCard, personalLoan, vehicleLoan, other }

extension LiabilityTypeExtension on LiabilityType {
  String get displayName {
    switch (this) {
      case LiabilityType.mortgage:
        return 'Hipoteca';
      case LiabilityType.creditCard:
        return 'Tarjeta de Crédito';
      case LiabilityType.personalLoan:
        return 'Préstamo Personal';
      case LiabilityType.vehicleLoan:
        return 'Préstamo Vehicular';
      case LiabilityType.other:
        return 'Otro';
    }
  }
}

enum AccountType { bank, wallet, crypto, investment, cash, creditCard }

enum CategoryType { income, expense }

enum TransactionType { income, expense, transfer }

enum BudgetPeriod { monthly, weekly }

/// Tipos de notificación del sistema
enum NotificationType {
  budgetWarning, // Presupuesto cerca del límite
  budgetExceeded, // Presupuesto excedido
  budgetOnTrack, // Presupuesto va bien (informativo)
  goalAchieved, // Meta alcanzada
  reminder, // Recordatorio general
  tip, // Tip educativo
  system, // Notificación del sistema
}

/// Prioridad de la notificación
enum NotificationPriority {
  low, // Informativo
  medium, // Importante
  high, // Urgente
  critical, // Crítico
}

/// Notificación de la aplicación
class AppNotification {
  final String id;
  final String userId;
  final NotificationType type;
  final NotificationPriority priority;
  final String title;
  final String message;
  final DateTime createdAt;
  final DateTime? readAt;
  final bool isRead;
  final String? actionRoute; // Ruta para navegar al hacer tap
  final String? relatedEntityId; // ID del presupuesto, meta, etc.
  final Map<String, dynamic>? metadata; // Datos adicionales

  AppNotification({
    required this.id,
    required this.userId,
    required this.type,
    required this.priority,
    required this.title,
    required this.message,
    required this.createdAt,
    this.readAt,
    this.isRead = false,
    this.actionRoute,
    this.relatedEntityId,
    this.metadata,
  });

  AppNotification copyWith({
    String? id,
    String? userId,
    NotificationType? type,
    NotificationPriority? priority,
    String? title,
    String? message,
    DateTime? createdAt,
    DateTime? readAt,
    bool? isRead,
    String? actionRoute,
    String? relatedEntityId,
    Map<String, dynamic>? metadata,
  }) {
    return AppNotification(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      type: type ?? this.type,
      priority: priority ?? this.priority,
      title: title ?? this.title,
      message: message ?? this.message,
      createdAt: createdAt ?? this.createdAt,
      readAt: readAt ?? this.readAt,
      isRead: isRead ?? this.isRead,
      actionRoute: actionRoute ?? this.actionRoute,
      relatedEntityId: relatedEntityId ?? this.relatedEntityId,
      metadata: metadata ?? this.metadata,
    );
  }
}

class Budget {
  final String id;
  final String userId;
  final String categoryId;
  final double amountLimit;
  final BudgetPeriod period;

  Budget({
    required this.id,
    required this.userId,
    required this.categoryId,
    required this.amountLimit,
    required this.period,
  });
}

/// Historial de un período específico de un presupuesto
/// Guarda el límite y gasto real de cada mes/semana
class BudgetPeriodHistory {
  final String id;
  final String budgetId;
  final String categoryId;
  final String userId;
  final DateTime periodStart; // Inicio del período (1 de mes o lunes)
  final DateTime periodEnd; // Fin del período
  final double plannedLimit; // Límite planificado en ese período
  final double actualSpent; // Gasto real en ese período
  final BudgetPeriod periodType; // weekly o monthly
  final bool isClosed; // Si el período ya terminó

  BudgetPeriodHistory({
    required this.id,
    required this.budgetId,
    required this.categoryId,
    required this.userId,
    required this.periodStart,
    required this.periodEnd,
    required this.plannedLimit,
    required this.actualSpent,
    required this.periodType,
    this.isClosed = false,
  });

  /// Porcentaje de uso del presupuesto
  double get usagePercentage =>
      plannedLimit > 0 ? actualSpent / plannedLimit : 0;

  /// Si se pasó del límite
  bool get isOverBudget => actualSpent > plannedLimit;

  /// Cuánto ahorró o se pasó
  double get difference => plannedLimit - actualSpent;

  /// Nombre del período (ej: "Enero 2024", "Sem 5, 2024")
  String get periodName {
    if (periodType == BudgetPeriod.monthly) {
      final months = [
        'Ene',
        'Feb',
        'Mar',
        'Abr',
        'May',
        'Jun',
        'Jul',
        'Ago',
        'Sep',
        'Oct',
        'Nov',
        'Dic',
      ];
      return '${months[periodStart.month - 1]} ${periodStart.year}';
    } else {
      final weekOfYear =
          ((periodStart.difference(DateTime(periodStart.year, 1, 1)).inDays) /
                  7)
              .ceil() +
          1;
      return 'Sem $weekOfYear, ${periodStart.year}';
    }
  }

  BudgetPeriodHistory copyWith({double? actualSpent, bool? isClosed}) {
    return BudgetPeriodHistory(
      id: id,
      budgetId: budgetId,
      categoryId: categoryId,
      userId: userId,
      periodStart: periodStart,
      periodEnd: periodEnd,
      plannedLimit: plannedLimit,
      actualSpent: actualSpent ?? this.actualSpent,
      periodType: periodType,
      isClosed: isClosed ?? this.isClosed,
    );
  }
}

class Account {
  final String id;
  final String name;
  final AccountType type;
  final String currency;
  final double balance;
  final bool
  isSpendingAccount; // True: Suma a Saldo Disponible. False: Solo Patrimonio.
  final String? iconCode;
  final String? colorHex;
  final String? subtype; // savings, checking, debit, credit
  // Detalles específicos
  final String? bankName;
  final String? accountNumber;
  final String? seedPhrase; // Ojo: sensible
  final String? publicAddress;
  final double? creditLimit;

  Account({
    required this.id,
    required this.name,
    required this.type,
    required this.currency,
    required this.balance,
    this.isSpendingAccount = true,
    this.iconCode,
    this.colorHex,
    this.bankName,
    this.accountNumber,
    this.seedPhrase,
    this.publicAddress,
    this.creditLimit,
    this.subtype,
  });
}

class Asset {
  final String id;
  final String name;
  final AssetType type;
  final String currency;
  final double estimatedValue;
  final String? location;
  final String? notes;

  Asset({
    required this.id,
    required this.name,
    required this.type,
    required this.currency,
    required this.estimatedValue,
    this.location,
    this.notes,
  });
}

class Liability {
  final String id;
  final String name;
  final LiabilityType type;
  final String currency;
  final double totalAmount;
  final double remainingAmount;
  final double? interestRate;
  final DateTime? dueDate;

  Liability({
    required this.id,
    required this.name,
    required this.type,
    required this.currency,
    required this.totalAmount,
    required this.remainingAmount,
    this.interestRate,
    this.dueDate,
  });
}

class FinancialSummary {
  final double availableBalance; // Solo cuentas spending
  final double totalAssets; // Todas las cuentas + Assets
  final double totalLiabilities; // Suma de Liabilities
  final double netWorth; // Assets - Liabilities
  final List<Account> accounts;
  final List<Transaction> recentTransactions;

  FinancialSummary({
    required this.availableBalance,
    required this.totalAssets,
    required this.totalLiabilities,
    required this.netWorth,
    required this.accounts,
    this.recentTransactions = const [],
  });
}

class Category {
  final String id;
  final String userId;
  final String name;
  final String? iconCode;
  final String? colorHex;
  final String? parentId;
  final CategoryType type;
  final List<Category> subCategories;

  Category({
    required this.id,
    required this.userId,
    required this.name,
    this.iconCode,
    this.colorHex,
    this.parentId,
    required this.type,
    this.subCategories = const [],
  });
}

class Transaction {
  final String id;
  final String userId;
  final String accountId;
  final double amount;
  final TransactionType type;
  final String? category; // Texto para compatibilidad
  final String? categoryId; // Referencia a la nueva categoría
  final DateTime date;
  final String? note;
  final String? toAccountId; // Para transferencias

  Transaction({
    required this.id,
    required this.userId,
    required this.accountId,
    required this.amount,
    required this.type,
    this.category,
    this.categoryId,
    required this.date,
    this.note,
    this.toAccountId,
  });
}
