import 'package:equatable/equatable.dart';
import 'category_entity.dart';
import 'payee_entity.dart';

/// Entidad de dominio para Transacción
class TransactionEntity extends Equatable {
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

  /// Full Category Entity (Populated via JOIN)
  final CategoryEntity? category;

  /// Full Payee Entity (Populated via JOIN)
  final PayeeEntity? payee;

  /// Type of transaction ('income', 'expense', 'transfer')
  final String type;

  /// Transaction amount
  final double amount;

  /// Optional description
  final String? description;

  /// Date of the transaction
  final DateTime transactionDate;

  /// Source account ID (for transfers)
  final int? fromAccountId;

  /// Destination account ID (for transfers)
  final int? toAccountId;

  /// Additional notes
  final String? notes;

  /// Comma-separated tags
  final String? tags;

  /// Whether the transaction is recurring
  final bool isRecurring;

  /// Whether the transaction is pending (not clear/confirmed yet)
  final bool isPending;

  /// Creation timestamp
  final DateTime createdAt;

  /// Last update timestamp
  final DateTime updatedAt;

  /// Creates a new [TransactionEntity] instance
  const TransactionEntity({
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
    this.isPending = false,
    required this.createdAt,
    required this.updatedAt,
    this.category,
    this.payee,
  });

  /// Verifica si es ingreso
  bool get isIncome => type == 'income';

  /// Verifica si es gasto
  bool get isExpense => type == 'expense';

  /// Verifica si es transferencia
  bool get isTransfer => type == 'transfer';

  /// Lista de tags separados por coma
  List<String> get tagList {
    if (tags == null || tags!.isEmpty) return [];
    return tags!.split(',').map((t) => t.trim()).toList();
  }

  /// Creates a copy of this entity with the given fields replaced with new values
  TransactionEntity copyWith({
    int? id,
    int? userId,
    int? accountId,
    int? categoryId,
    int? payeeId,
    String? type,
    double? amount,
    String? description,
    DateTime? transactionDate,
    int? fromAccountId,
    int? toAccountId,
    String? notes,
    String? tags,
    bool? isRecurring,
    bool? isPending,
    DateTime? createdAt,
    DateTime? updatedAt,
    CategoryEntity? category,
    PayeeEntity? payee,
  }) {
    return TransactionEntity(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      accountId: accountId ?? this.accountId,
      categoryId: categoryId ?? this.categoryId,
      payeeId: payeeId ?? this.payeeId,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      description: description ?? this.description,
      transactionDate: transactionDate ?? this.transactionDate,
      fromAccountId: fromAccountId ?? this.fromAccountId,
      toAccountId: toAccountId ?? this.toAccountId,
      notes: notes ?? this.notes,
      tags: tags ?? this.tags,
      isRecurring: isRecurring ?? this.isRecurring,
      isPending: isPending ?? this.isPending,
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
        transactionDate,
        fromAccountId,
        toAccountId,
        notes,
        tags,
        isRecurring,
        isPending,
        createdAt,
        updatedAt,
        category,
        payee,
      ];

  @override
  String toString() {
    return 'TransactionEntity(id: $id, type: $type, amount: $amount)';
  }
}
