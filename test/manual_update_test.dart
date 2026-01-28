import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:dio/dio.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:personal_finance/features/update/data/services/update_checker_service.dart';
import 'package:personal_finance/features/update/data/services/update_download_service.dart';

class MockDio extends Mock implements Dio {}

void main() {
  late MockDio mockDio;

  setUp(() {
    mockDio = MockDio();
    PackageInfo.setMockInitialValues(
      appName: 'Life OS Finance',
      packageName: 'com.mestocker.finance',
      version: '1.0.0',
      buildNumber: '1',
      buildSignature: '',
    );
  });

  test('Update Checker and Download Integration (Mocked)', () async {
    // 1. Setup Mock for Update Check
    // When checking for updates, return a valid update response
    when(() =>
            mockDio.get(any(), queryParameters: any(named: 'queryParameters')))
        .thenAnswer((_) async => Response(
              requestOptions: RequestOptions(path: ''),
              statusCode: 200,
              data: {
                'update_available': true,
                'latest_version': '1.0.5',
                'download_url': 'http://mock.dl/update.exe',
                'changelog': 'Mock notes',
                'is_mandatory': false,
                'build_number': 5
              },
            ));

    // 2. Setup Mock for Download
    // When downloading, simulate success
    when(() => mockDio.download(any(), any(),
            onReceiveProgress: any(named: 'onReceiveProgress')))
        .thenAnswer((invocation) async {
      // Simulate creating the file
      final String savePath = invocation.positionalArguments[1];
      File(savePath).createSync(recursive: true);
      return Response(
          requestOptions: RequestOptions(path: ''), statusCode: 200);
    });

    // 3. Perform Check
    final checker = UpdateCheckerService(dio: mockDio);
    final info = await checker.check();

    expect(info, isNotNull);
    expect(info!.version, '1.0.5');
    expect(info.downloadUrl, 'http://mock.dl/update.exe');

    // 4. Perform Download
    final downloader = UpdateDownloadService(dio: mockDio);
    final file = await downloader.downloadUpdate(info.downloadUrl,
        customPath: 'test_update.exe');

    expect(file.path, 'test_update.exe');
    expect(file.existsSync(), true);

    // Cleanup
    if (file.existsSync()) {
      file.deleteSync();
    }
  });

  test('Update Checker handles no updates', () async {
    when(() =>
            mockDio.get(any(), queryParameters: any(named: 'queryParameters')))
        .thenAnswer((_) async => Response(
              requestOptions: RequestOptions(path: ''),
              statusCode: 200,
              data: {
                'update_available': false,
              },
            ));

    final checker = UpdateCheckerService(dio: mockDio);
    final info = await checker.check();

    expect(info, isNull);
  });
}
