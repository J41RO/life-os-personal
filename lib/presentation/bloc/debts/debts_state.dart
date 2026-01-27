import 'package:equatable/equatable.dart';
import '../../../domain/entities/debt_entity.dart';

abstract class DebtsState extends Equatable {
  const DebtsState();

  @override
  List<Object?> get props => [];
}

class DebtsInitial extends DebtsState {}

class DebtsLoading extends DebtsState {}

class DebtsLoaded extends DebtsState {
  final List<DebtEntity> liabilities;
  final List<DebtEntity> assets;
  final List<String> seenNotificationKeys;

  const DebtsLoaded({
    required this.liabilities,
    required this.assets,
    this.seenNotificationKeys = const [],
  });

  @override
  List<Object> get props => [liabilities, assets, seenNotificationKeys];
}

class DebtsError extends DebtsState {
  final String message;
  const DebtsError(this.message);

  @override
  List<Object?> get props => [message];
}

class DebtOperationSuccess extends DebtsState {
  final String message;
  const DebtOperationSuccess(this.message);

  @override
  List<Object?> get props => [message];
}
