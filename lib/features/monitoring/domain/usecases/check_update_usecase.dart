import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/app_update_info.dart';
import '../repositories/monitoring_repository.dart';

class CheckUpdateUseCase {
  final MonitoringRepository repository;

  CheckUpdateUseCase(this.repository);

  Future<Either<Failure, AppUpdateInfo>> call(
      {required String currentVersion}) async {
    return await repository.checkUpdate(currentVersion: currentVersion);
  }
}
