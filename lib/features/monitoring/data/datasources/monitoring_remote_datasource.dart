import 'package:dio/dio.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/app_update_info_model.dart';

abstract class MonitoringRemoteDataSource {
  Future<AppUpdateInfoModel> checkUpdate(String currentVersion);
}

class MonitoringRemoteDataSourceImpl implements MonitoringRemoteDataSource {
  final Dio dio;

  MonitoringRemoteDataSourceImpl({required this.dio});

  @override
  Future<AppUpdateInfoModel> checkUpdate(String currentVersion) async {
    try {
      final response = await dio.get(
        '${ApiConstants.baseUrl}${ApiConstants.checkUpdateEndpoint}',
        queryParameters: {'current_version': currentVersion},
      );

      return AppUpdateInfoModel.fromJson(response.data);
    } on DioException catch (e) {
      throw ServerException(message: e.message ?? 'Unknown Server Error');
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }
}
