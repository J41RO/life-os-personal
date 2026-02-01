import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../entities/financial_entities.dart';
import '../repositories/i_debt_repository.dart';
import '../repositories/i_user_repository.dart';

/// Caso de uso para registrar una nueva deuda en el sistema.
/// Lógica: Obtiene el usuario actual y delega al repositorio de deudas.
class CreateDebtUseCase {
  final IDebtRepository repository;
  final IUserRepository userRepository;

  CreateDebtUseCase({required this.repository, required this.userRepository});

  Future<Either<Failure, void>> call(Liability debt) async {
    // Necesitamos el ID del usuario para vincular el pasivo correctamente en la DB
    final userResult = await userRepository.getUser();
    return userResult.fold(
      (failure) => Left(failure),
      (user) => repository.saveDebt(debt, user.id),
    );
  }
}
