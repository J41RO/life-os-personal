import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../repositories/i_debt_repository.dart';

/// Caso de uso para eliminar un pasivo del registro.
/// Lógica: Acción destructiva que remueve la fila de la tabla liabilities.
class DeleteDebtUseCase {
  final IDebtRepository repository;

  DeleteDebtUseCase({required this.repository});

  Future<Either<Failure, void>> call(String id) async {
    return repository.deleteDebt(id);
  }
}
