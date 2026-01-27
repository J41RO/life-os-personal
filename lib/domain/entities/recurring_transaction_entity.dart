import 'package:equatable/equatable.dart';
import 'category_entity.dart';
import 'payee_entity.dart';

enum Frequency {
  daily,
  weekly,
  biweekly,
  monthly,
  quarterly,
  yearly,
}

class RecurringTransactionEntity extends Equatable {
  final int? id;
  final int userId;
  final int accountId;
  final int? categoryId;
  final int? payeeId;
  final String type; // 'income', 'expense', 'transfer'
  final double amount;
  final String? description;
  final Frequency frequency;
  final DateTime startDate;
  final DateTime nextRunDate;
  final DateTime? lastRunDate;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  // Relations
  final CategoryEntity? category;
  final PayeeEntity? payee;

  const RecurringTransactionEntity({
    this.id,
    required this.userId,
    required this.accountId,
    this.categoryId,
    this.payeeId,
    required this.type,
    required this.amount,
    this.description,
    required this.frequency,
    required this.startDate,
    required this.nextRunDate,
    this.lastRunDate,
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
    this.category,
    this.payee,
  });

  bool get isIncome => type == 'income';
  bool get isExpense => type == 'expense';
  bool get isTransfer => type == 'transfer';

  RecurringTransactionEntity copyWith({
    int? id,
    int? userId,
    int? accountId,
    int? categoryId,
    int? payeeId,
    String? type,
    double? amount,
    String? description,
    Frequency? frequency,
    DateTime? startDate,
    DateTime? nextRunDate,
    DateTime? lastRunDate,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
    CategoryEntity? category,
    PayeeEntity? payee,
  }) {
    return RecurringTransactionEntity(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      accountId: accountId ?? this.accountId,
      categoryId: categoryId ?? this.categoryId,
      payeeId: payeeId ?? this.payeeId,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      description: description ?? this.description,
      frequency: frequency ?? this.frequency,
      startDate: startDate ?? this.startDate,
      nextRunDate: nextRunDate ?? this.nextRunDate,
      lastRunDate: lastRunDate ?? this.lastRunDate,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      category: category ?? this.category,
      payee: payee ?? this.payee,
    );
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        accountId,
        categoryId,
        payeeId,
        type,
        amount,
        description,
        frequency,
        startDate,
        nextRunDate,
        lastRunDate,
        isActive,
        createdAt,
        updatedAt,
        category,
        payee,
      ];
}
