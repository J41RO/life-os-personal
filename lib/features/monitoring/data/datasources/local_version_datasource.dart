import 'package:package_info_plus/package_info_plus.dart';

abstract class LocalVersionDataSource {
  Future<String> getVersion();
}

class LocalVersionDataSourceImpl implements LocalVersionDataSource {
  @override
  Future<String> getVersion() async {
    final packageInfo = await PackageInfo.fromPlatform();
    return packageInfo.version;
  }
}
