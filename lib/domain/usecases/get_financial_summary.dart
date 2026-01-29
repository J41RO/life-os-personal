import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../../core/usecases/usecase.dart';
import '../repositories/i_user_repository.dart';
import '../entities/financial_entities.dart';

class GetFinancialSummary implements UseCase<FinancialSummary, NoParams> {
  final IUserRepository repository;

  GetFinancialSummary(this.repository);

  @override
  Future<Either<Failure, FinancialSummary>> call(NoParams params) async {
    return await repository.getFinancialSummary();
  }
}
