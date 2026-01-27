import 'package:equatable/equatable.dart';
import '../../domain/entities/debt_entity.dart';

class DebtModel extends Equatable {
  final int? id;
  final int userId;
  final String type;
  final double amount;
  final double currentBalance;
  final double? interestRate;
  final String dueDate;
  final String contactName;
  final String? description;
  final int isPaid;
  final String createdAt;
  final String updatedAt;

  const DebtModel({
    this.id,
    required this.userId,
    required this.type,
    required this.amount,
    required this.currentBalance,
    this.interestRate,
    required this.dueDate,
    required this.contactName,
    this.description,
    required this.isPaid,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Factory factory to create a [DebtModel] from an Entity
  factory DebtModel.fromEntity(DebtEntity entity) {
    return DebtModel(
      id: entity.id,
      userId: entity.userId,
      type: entity.type,
      amount: entity.amount,
      currentBalance: entity.currentBalance,
      interestRate: entity.interestRate,
      dueDate: entity.dueDate.toIso8601String(),
      contactName: entity.contactName,
      description: entity.description,
      isPaid: entity.isPaid ? 1 : 0,
      createdAt: entity.createdAt.toIso8601String(),
      updatedAt: entity.updatedAt.toIso8601String(),
    );
  }

  /// Factory to create a [DebtModel] from a Map (Database)
  factory DebtModel.fromMap(Map<String, dynamic> map) {
    return DebtModel(
      id: map['id'] as int?,
      userId: map['user_id'] as int,
      type: map['type'] as String,
      amount: (map['amount'] as num).toDouble(),
      currentBalance: (map['current_balance'] as num).toDouble(),
      interestRate: map['interest_rate'] != null
          ? (map['interest_rate'] as num).toDouble()
          : null,
      dueDate: map['due_date'] as String,
      contactName: map['contact_name'] as String,
      description: map['description'] as String?,
      isPaid: (map['is_paid'] as int?) ?? 0,
      createdAt: map['created_at'] as String,
      updatedAt: map['updated_at'] as String,
    );
  }

  /// Converts this model to a Map for Database insertion
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'type': type,
      'amount': amount,
      'current_balance': currentBalance,
      'interest_rate': interestRate,
      'due_date': dueDate,
      'contact_name': contactName,
      'description': description,
      'is_paid': isPaid,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  /// Converts this model to a Domain Entity
  DebtEntity toEntity() {
    return DebtEntity(
      id: id,
      userId: userId,
      type: type,
      amount: amount,
      currentBalance: currentBalance,
      interestRate: interestRate,
      dueDate: DateTime.parse(dueDate),
      contactName: contactName,
      description: description,
      isPaid: isPaid == 1,
      createdAt: DateTime.parse(createdAt),
      updatedAt: DateTime.parse(updatedAt),
    );
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        type,
        amount,
        currentBalance,
        interestRate,
        dueDate,
        contactName,
        description,
        isPaid,
        createdAt,
        updatedAt,
      ];
}
