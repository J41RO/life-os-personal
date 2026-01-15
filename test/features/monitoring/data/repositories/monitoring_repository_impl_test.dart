import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:personal_finance/features/monitoring/data/datasources/local_version_datasource.dart';
import 'package:personal_finance/features/monitoring/data/datasources/monitoring_remote_datasource.dart';
import 'package:personal_finance/features/monitoring/data/models/app_update_info_model.dart';
import 'package:personal_finance/features/monitoring/data/repositories/monitoring_repository_impl.dart';
import 'package:personal_finance/features/monitoring/domain/entities/app_status.dart';

import 'monitoring_repository_impl_test.mocks.dart';

@GenerateMocks([MonitoringRemoteDataSource, LocalVersionDataSource])
void main() {
  late MonitoringRepositoryImpl repository;
  late MockMonitoringRemoteDataSource mockRemoteDataSource;
  late MockLocalVersionDataSource mockLocalDataSource;

  setUp(() {
    mockRemoteDataSource = MockMonitoringRemoteDataSource();
    mockLocalDataSource = MockLocalVersionDataSource();
    repository = MonitoringRepositoryImpl(
      remoteDataSource: mockRemoteDataSource,
      localDataSource: mockLocalDataSource,
    );
  });

  const tLocalVersion = '1.0.0';

  group('getAppStatus', () {
    test(
      'should return AppUpdateStatus.optionalUpdate when remote version is higher and not mandatory (Case A)',
      () async {
        // arrange
        when(mockLocalDataSource.getVersion())
            .thenAnswer((_) async => tLocalVersion);
        when(mockRemoteDataSource.checkUpdate(any)).thenAnswer(
          (_) async => const AppUpdateInfoModel(
            updateAvailable: true,
            latestVersion: '1.0.1',
            buildNumber: 2,
            downloadUrl: '',
            isMandatory: false,
            changelog: '',
          ),
        );

        // act
        final result = await repository.getAppStatus();

        // assert
        expect(result, const Right(AppUpdateStatus.optionalUpdate));
      },
    );

    test(
      'should return AppUpdateStatus.mandatoryUpdate when remote version is higher and mandatory (Case B)',
      () async {
        // arrange
        when(mockLocalDataSource.getVersion())
            .thenAnswer((_) async => tLocalVersion);
        when(mockRemoteDataSource.checkUpdate(any)).thenAnswer(
          (_) async => const AppUpdateInfoModel(
            updateAvailable: true,
            latestVersion: '2.0.0',
            buildNumber: 3,
            downloadUrl: '',
            isMandatory: true,
            changelog: '',
          ),
        );

        // act
        final result = await repository.getAppStatus();

        // assert
        expect(result, const Right(AppUpdateStatus.mandatoryUpdate));
      },
    );

    test(
      'should return AppUpdateStatus.upToDate when remote version is same',
      () async {
        // arrange
        when(mockLocalDataSource.getVersion())
            .thenAnswer((_) async => tLocalVersion);
        when(mockRemoteDataSource.checkUpdate(any)).thenAnswer(
          (_) async => const AppUpdateInfoModel(
            updateAvailable: false,
            latestVersion: '1.0.0',
            buildNumber: 1,
            downloadUrl: '',
            isMandatory: false,
            changelog: '',
          ),
        );

        // act
        final result = await repository.getAppStatus();

        // assert
        expect(result, const Right(AppUpdateStatus.upToDate));
      },
    );

    test(
      'should return AppUpdateStatus.optionalUpdate when 1.10.0 > 1.9.0 (SemVer Check)',
      () async {
        // arrange
        when(mockLocalDataSource.getVersion()).thenAnswer((_) async => '1.9.0');
        when(mockRemoteDataSource.checkUpdate(any)).thenAnswer(
          (_) async => const AppUpdateInfoModel(
            updateAvailable: true,
            latestVersion: '1.10.0',
            buildNumber: 10,
            downloadUrl: '',
            isMandatory: false,
            changelog: '',
          ),
        );

        // act
        final result = await repository.getAppStatus();

        // assert
        expect(result, const Right(AppUpdateStatus.optionalUpdate));
      },
    );
  });
}
