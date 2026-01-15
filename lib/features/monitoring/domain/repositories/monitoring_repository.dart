import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/app_update_info.dart';
import '../entities/app_status.dart';

abstract class MonitoringRepository {
  Future<Either<Failure, AppUpdateStatus>> getAppStatus();
  Future<Either<Failure, AppUpdateInfo>> checkUpdate(
      {required String currentVersion});
}
