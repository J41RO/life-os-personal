import 'package:dartz/dartz.dart';
import 'package:pub_semver/pub_semver.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/app_update_info.dart';
import '../../domain/entities/app_status.dart';
import '../../domain/repositories/monitoring_repository.dart';
import '../datasources/monitoring_remote_datasource.dart';
import '../datasources/local_version_datasource.dart';

class MonitoringRepositoryImpl implements MonitoringRepository {
  final MonitoringRemoteDataSource remoteDataSource;
  final LocalVersionDataSource localDataSource;

  MonitoringRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<Either<Failure, AppUpdateStatus>> getAppStatus() async {
    try {
      final localVersionString = await localDataSource.getVersion();
      final remoteInfoModel =
          await remoteDataSource.checkUpdate(localVersionString);

      final current = Version.parse(localVersionString);
      final latest = Version.parse(remoteInfoModel.latestVersion);

      if (latest > current) {
        if (remoteInfoModel.isMandatory) {
          return const Right(AppUpdateStatus.mandatoryUpdate);
        }
        return const Right(AppUpdateStatus.optionalUpdate);
      }
      return const Right(AppUpdateStatus.upToDate);
    } on ServerException catch (e) {
      // Fail Open: Return upToDate on server error?
      // User instruction: "Retorna Failure (Left). Dejaremos que el BLoC decida"
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, AppUpdateInfo>> checkUpdate(
      {required String currentVersion}) async {
    try {
      final remoteUpdateInfo =
          await remoteDataSource.checkUpdate(currentVersion);
      return Right(remoteUpdateInfo);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
