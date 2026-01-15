import 'package:flutter_test/flutter_test.dart';
import 'package:personal_finance/features/monitoring/data/models/app_update_info_model.dart';
import 'package:personal_finance/features/monitoring/domain/entities/app_update_info.dart';

void main() {
  const tAppUpdateInfoModel = AppUpdateInfoModel(
    updateAvailable: true,
    latestVersion: '1.0.0',
    buildNumber: 1,
    downloadUrl: 'https://example.com/download.exe',
    isMandatory: false,
    changelog: 'Initial Release',
  );

  test(
    'should be a subclass of AppUpdateInfo entity',
    () async {
      expect(tAppUpdateInfoModel, isA<AppUpdateInfo>());
    },
  );

  group('fromJson', () {
    test(
      'should return a valid model when the JSON is valid',
      () async {
        // arrange
        final Map<String, dynamic> jsonMap = {
          "update_available": true,
          "latest_version": "1.0.0",
          "build_number": 1,
          "download_url": "https://example.com/download.exe",
          "is_mandatory": false,
          "changelog": "Initial Release"
        };
        // act
        final result = AppUpdateInfoModel.fromJson(jsonMap);
        // assert
        expect(result, tAppUpdateInfoModel);
      },
    );
  });
}
