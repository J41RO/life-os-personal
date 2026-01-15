import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/app_status.dart';
import '../repositories/monitoring_repository.dart';

class CheckStartupStatusUseCase {
  final MonitoringRepository repository;

  CheckStartupStatusUseCase(this.repository);

  Future<Either<Failure, AppUpdateStatus>> call() async {
    return await repository.getAppStatus();
  }
}
