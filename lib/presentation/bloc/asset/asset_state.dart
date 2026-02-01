import 'package:equatable/equatable.dart';
import 'package:life_os_finance/domain/entities/financial_entities.dart';

/// Posibles estados de la gestión de activos (Bienes).
abstract class AssetState extends Equatable {
  const AssetState();

  @override
  List<Object?> get props => [];
}

class AssetInitial extends AssetState {}

class AssetLoading extends AssetState {}

class AssetLoaded extends AssetState {
  final List<Asset> assets;
  const AssetLoaded(this.assets);

  @override
  List<Object?> get props => [assets];
}

class AssetError extends AssetState {
  final String message;
  const AssetError(this.message);

  @override
  List<Object?> get props => [message];
}

class AssetOperationSuccess extends AssetState {}
