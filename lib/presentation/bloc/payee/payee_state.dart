part of 'payee_bloc.dart';

enum PayeeStatus { initial, loading, success, failure }

class PayeeState extends Equatable {
  final PayeeStatus status;
  final List<PayeeEntity> payees;
  final String? errorMessage;

  const PayeeState({
    this.status = PayeeStatus.initial,
    this.payees = const [],
    this.errorMessage,
  });

  PayeeState copyWith({
    PayeeStatus? status,
    List<PayeeEntity>? payees,
    String? errorMessage,
  }) {
    return PayeeState(
      status: status ?? this.status,
      payees: payees ?? this.payees,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, payees, errorMessage];
}
