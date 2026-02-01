import 'package:equatable/equatable.dart';
import 'package:life_os_finance/domain/entities/financial_entities.dart';

/// Posibles estados de la gestión de deudas.
abstract class DebtState extends Equatable {
  const DebtState();

  @override
  List<Object?> get props => [];
}

/// Estado inicial.
class DebtInitial extends DebtState {}

/// Estado de carga (procesando petición).
class DebtLoading extends DebtState {}

/// Estado de éxito: Lista de deudas recuperada.
class DebtLoaded extends DebtState {
  final List<Liability> debts;
  const DebtLoaded(this.debts);

  @override
  List<Object?> get props => [debts];
}

/// Estado de error con mensaje descriptivo.
class DebtError extends DebtState {
  final String message;
  const DebtError(this.message);

  @override
  List<Object?> get props => [message];
}

/// Estado tras una operación exitosa (Creación/Eliminación) para gatillar refrescos.
class DebtOperationSuccess extends DebtState {}
