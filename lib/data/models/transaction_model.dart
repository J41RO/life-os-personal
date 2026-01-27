import 'package:equatable/equatable.dart';
import '../../domain/entities/transaction_entity.dart';
import '../../domain/entities/category_entity.dart';
import '../../domain/entities/payee_entity.dart';

/// Modelo de datos para Transacción
class TransactionModel extends Equatable {
  /// The unique identifier of the transaction
  final int? id;

  /// ID of the user who owns this transaction
  final int userId;

  /// ID of the account involved
  final int accountId;

  /// ID of the category (optional for transfers)
  final int? categoryId;

  /// ID of the payee (optional)
  final int? payeeId;

  /// Type of transaction ('income', 'expense', 'transfer')
  final String type;

  /// Transaction amount
  final double amount;

  /// Optional description
  final String? description;

  /// Date of the transaction (ISO 8601 string: 'YYYY-MM-DD')
  final String transactionDate;

  /// Source account ID (for transfers)
  final int? fromAccountId;

  /// Destination account ID (for transfers)
  final int? toAccountId;

  /// Additional notes
  final String? notes;

  /// Comma-separated tags
  final String? tags;

  /// Full Category Object (from JOIN)
  final CategoryEntity? category;

  /// Full Payee Object (from JOIN)
  final PayeeEntity? payee;

  /// Whether the transaction is recurring (1 or 0)
  final int isRecurring;

  /// Whether the transaction is pending (1 or 0)
  final int isPending;

  /// Creation timestamp (ISO 8601 string)
  final String createdAt;

  /// Last update timestamp (ISO 8601 string)
  final String updatedAt;

  /// Creates a new [TransactionModel] instance
  const TransactionModel({
    this.id,
    required this.userId,
    required this.accountId,
    this.categoryId,
    this.payeeId,
    required this.type,
    required this.amount,
    this.description,
    required this.transactionDate,
    this.fromAccountId,
    this.toAccountId,
    this.notes,
    this.tags,
    required this.isRecurring,
    this.isPending = 0,
    required this.createdAt,
    required this.updatedAt,
    this.category,
    this.payee,
  });

  /// Creates a [TransactionModel] from a Map (Database)
  factory TransactionModel.fromMap(Map<String, dynamic> map) {
    return TransactionModel(
      id: map['id'] as int?,
      userId: map['user_id'] as int,
      accountId: map['account_id'] as int,
      categoryId: map['category_id'] as int?,
      payeeId: map['payee_id'] as int?,
      type: map['type'] as String,
      amount: (map['amount'] as num).toDouble(),
      description: map['description'] as String?,
      transactionDate: map['transaction_date'] as String,
      fromAccountId: map['from_account_id'] as int?,
      toAccountId: map['to_account_id'] as int?,
      notes: map['notes'] as String?,
      tags: map['tags'] as String?,
      isRecurring: map['is_recurring'] as int,
      isPending: (map['is_pending'] as int?) ?? 0, // Default to 0 iF missing
      createdAt: map['created_at'] as String,
      updatedAt: map['updated_at'] as String,
      category: map['cat_id'] != null
          ? CategoryEntity(
              id: map['cat_id'] as int,
              userId: map['user_id'] as int, // Assuming same user
              name: map['cat_name'] as String,
              type: map['cat_type'] as String? ?? 'expense', // Fallback
              icon: map['cat_icon'] as String?,
              color: map['cat_color'] as String?,
              parentId: map['cat_parent_id'] as int?,
              createdAt: DateTime.now(), // detail not needed
              updatedAt: DateTime.now(), // detail not needed
            )
          : null,
      payee: map['payee_id'] != null
          ? PayeeEntity(
              id: map['payee_id'] as int,
              userId: map['user_id'] as int,
              name: map['payee_name'] as String,
              type: map['payee_type'] as String?,
              icon: map['payee_icon'] as String?,
              createdAt: DateTime.now(),
              updatedAt: DateTime.now(),
            )
          : null,
    );
  }

  /// Converts this [TransactionModel] to a Map (Database)
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'user_id': userId,
      'account_id': accountId,
      if (categoryId != null) 'category_id': categoryId,
      if (payeeId != null) 'payee_id': payeeId,
      'type': type,
      'amount': amount,
      if (description != null) 'description': description,
      'transaction_date': transactionDate,
      if (fromAccountId != null) 'from_account_id': fromAccountId,
      if (toAccountId != null) 'to_account_id': toAccountId,
      if (notes != null) 'notes': notes,
      if (tags != null) 'tags': tags,
      'is_recurring': isRecurring,
      'is_pending': isPending,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  /// Creates a [TransactionModel] from a [TransactionEntity]
  factory TransactionModel.fromEntity(TransactionEntity entity) {
    return TransactionModel(
      id: entity.id,
      userId: entity.userId,
      accountId: entity.accountId,
      categoryId: entity.categoryId,
      payeeId: entity.payeeId,
      type: entity.type,
      amount: entity.amount,
      description: entity.description,
      transactionDate: entity.transactionDate.toIso8601String().split('T')[0],
      fromAccountId: entity.fromAccountId,
      toAccountId: entity.toAccountId,
      notes: entity.notes,
      tags: entity.tags,
      isRecurring: entity.isRecurring ? 1 : 0,
      isPending: entity.isPending ? 1 : 0,
      createdAt: entity.createdAt.toIso8601String(),
      updatedAt: entity.updatedAt.toIso8601String(),
    );
  }

  /// Converts this [TransactionModel] to a [TransactionEntity]
  TransactionEntity toEntity() {
    return TransactionEntity(
      id: id,
      userId: userId,
      accountId: accountId,
      categoryId: categoryId,
      payeeId: payeeId,
      type: type,
      amount: amount,
      description: description,
      transactionDate: DateTime.parse(transactionDate),
      fromAccountId: fromAccountId,
      toAccountId: toAccountId,
      notes: notes,
      tags: tags,
      isRecurring: isRecurring == 1,
      isPending: isPending == 1,
      createdAt: DateTime.parse(createdAt),
      updatedAt: DateTime.parse(updatedAt),
      category: category,
      payee: payee,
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
        transactionDate,
        fromAccountId,
        toAccountId,
        notes,
        tags,
        isRecurring,
        isPending,
        createdAt,
        updatedAt,
      ];

  @override
  String toString() {
    return 'TransactionModel(id: $id, type: $type, amount: $amount)';
  }
}
