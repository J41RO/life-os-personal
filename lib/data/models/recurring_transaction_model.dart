import '../../domain/entities/recurring_transaction_entity.dart';
import '../../domain/entities/category_entity.dart';
import '../../domain/entities/payee_entity.dart';
import 'category_model.dart';
import 'payee_model.dart';

class RecurringTransactionModel extends RecurringTransactionEntity {
  const RecurringTransactionModel({
    super.id,
    required super.userId,
    required super.accountId,
    super.categoryId,
    super.payeeId,
    required super.type,
    required super.amount,
    super.description,
    required super.frequency,
    required super.startDate,
    required super.nextRunDate,
    super.lastRunDate,
    super.isActive = true,
    required super.createdAt,
    required super.updatedAt,
    super.category,
    super.payee,
  });

  factory RecurringTransactionModel.fromMap(Map<String, dynamic> map) {
    return RecurringTransactionModel(
      id: map['id'] as int?,
      userId: map['user_id'] as int,
      accountId: map['account_id'] as int,
      categoryId: map['category_id'] as int?,
      payeeId: map['payee_id'] as int?,
      type: map['type'] as String,
      amount: (map['amount'] as num).toDouble(),
      description: map['description'] as String?,
      frequency: _parseFrequency(map['frequency'] as String),
      startDate: DateTime.parse(map['start_date'] as String),
      nextRunDate: DateTime.parse(map['next_run_date'] as String),
      lastRunDate: map['last_run_date'] != null
          ? DateTime.parse(map['last_run_date'] as String)
          : null,
      isActive: (map['is_active'] as int) == 1,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
      category: map['category_name'] != null ? _extractCategory(map) : null,
      payee: map['payee_name'] != null ? _extractPayee(map) : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'account_id': accountId,
      'category_id': categoryId,
      'payee_id': payeeId,
      'type': type,
      'amount': amount,
      'description': description,
      'frequency': frequency.name,
      'start_date': startDate.toIso8601String(),
      'next_run_date': nextRunDate.toIso8601String(),
      'last_run_date': lastRunDate?.toIso8601String(),
      'is_active': isActive ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory RecurringTransactionModel.fromEntity(
      RecurringTransactionEntity entity) {
    return RecurringTransactionModel(
      id: entity.id,
      userId: entity.userId,
      accountId: entity.accountId,
      categoryId: entity.categoryId,
      payeeId: entity.payeeId,
      type: entity.type,
      amount: entity.amount,
      description: entity.description,
      frequency: entity.frequency,
      startDate: entity.startDate,
      nextRunDate: entity.nextRunDate,
      lastRunDate: entity.lastRunDate,
      isActive: entity.isActive,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
      category: entity.category,
      payee: entity.payee,
    );
  }

  RecurringTransactionEntity toEntity() {
    return RecurringTransactionEntity(
      id: id,
      userId: userId,
      accountId: accountId,
      categoryId: categoryId,
      payeeId: payeeId,
      type: type,
      amount: amount,
      description: description,
      frequency: frequency,
      startDate: startDate,
      nextRunDate: nextRunDate,
      lastRunDate: lastRunDate,
      isActive: isActive,
      createdAt: createdAt,
      updatedAt: updatedAt,
      category: category,
      payee: payee,
    );
  }

  static Frequency _parseFrequency(String value) {
    return Frequency.values.firstWhere(
      (e) => e.name == value,
      orElse: () => Frequency.monthly,
    );
  }

  // Helper to extract category from JOIN columns
  static CategoryEntity _extractCategory(Map<String, dynamic> map) {
    // Check if we have prefix or direct columns.
    // In JOIN queries we typically alias columns like c.name as category_name
    return CategoryModel(
      id: map['category_id']
          as int?, // Using the FK directly or alias? Using FK for ID
      userId: map['user_id'] as int, // Reuse transaction user_id or specific?
      name: map['category_name'] as String,
      type: map['category_type'] ?? 'expense',
      icon: map['category_icon'],
      color: map['category_color'],
      parentId: null,
      isActive: 1, // simplified
      displayOrder: 0,
      createdAt:
          DateTime.now().toIso8601String(), // Placeholder for JOINed data
      updatedAt: DateTime.now().toIso8601String(),
    ).toEntity();
  }

  static PayeeEntity _extractPayee(Map<String, dynamic> map) {
    return PayeeModel(
      id: map['payee_id'] as int?,
      userId: map['user_id'] as int,
      name: map['payee_name'] as String,
      type: map['payee_type'],
      icon: map['payee_icon'],
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    ).toEntity();
  }
}
