import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../entities/financial_entities.dart';
import '../repositories/i_debt_repository.dart';
import '../repositories/i_user_repository.dart';

/// Caso de uso para recuperar todos los pasivos registrados del usuario.
/// Se utiliza para el Dashboard y la pantalla dedicada de gestión de deudas.
class GetDebtsUseCase {
  final IDebtRepository repository;
  final IUserRepository userRepository;

  GetDebtsUseCase({required this.repository, required this.userRepository});

  Future<Either<Failure, List<Liability>>> call() async {
    final userResult = await userRepository.getUser();
    return userResult.fold(
      (failure) => Left(failure),
      (user) => repository.getDebts(user.id),
    );
  }
}
