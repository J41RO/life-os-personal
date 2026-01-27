import 'package:equatable/equatable.dart';

/// Entity representing a debt or loan.
class DebtEntity extends Equatable {
  final int? id;
  final int userId;

  /// 'lend' (me deben) or 'borrow' (debo)
  final String type;

  /// Original amount of the debt
  final double amount;

  /// Current remaining balance to pay/receive
  final double currentBalance;

  /// Interest rate (Simple Amortization) % per year (optional)
  final double? interestRate;

  /// Due date for the debt
  final DateTime dueDate;

  /// Name of the person/entity involved
  final String contactName;

  /// Optional description or notes
  final String? description;

  /// Whether the debt is fully paid
  final bool isPaid;
  final DateTime createdAt;
  final DateTime updatedAt;

  const DebtEntity({
    this.id,
    required this.userId,
    required this.type,
    required this.amount,
    required this.currentBalance,
    this.interestRate,
    required this.dueDate,
    required this.contactName,
    this.description,
    this.isPaid = false,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Calculates days remaining until due date
  int get daysRemaining {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final due = DateTime(dueDate.year, dueDate.month, dueDate.day);
    return due.difference(today).inDays;
  }

  /// Calculates simple interest amount: Principal * Rate * Time(years)
  /// Note: This is a simplied view, usually interest increases balance.
  /// Here it might just be for display "Expected Interest".
  double get estimatedInterest {
    if (interestRate == null || interestRate == 0) return 0.0;
    // Simple calculation based on total duration from creation
    final durationInDays = dueDate.difference(createdAt).inDays;
    final years = durationInDays / 365.0;
    return amount * (interestRate! / 100) * years;
  }

  DebtEntity copyWith({
    int? id,
    int? userId,
    String? type,
    double? amount,
    double? currentBalance,
    double? interestRate,
    DateTime? dueDate,
    String? contactName,
    String? description,
    bool? isPaid,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return DebtEntity(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      currentBalance: currentBalance ?? this.currentBalance,
      interestRate: interestRate ?? this.interestRate,
      dueDate: dueDate ?? this.dueDate,
      contactName: contactName ?? this.contactName,
      description: description ?? this.description,
      isPaid: isPaid ?? this.isPaid,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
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
