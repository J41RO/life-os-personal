import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/device_registration_status.dart';
import '../../domain/repositories/device_repository.dart';
import '../models/device_registration_status_model.dart';

class DeviceRepositoryImpl implements DeviceRepository {
  final Dio dio;
  final SharedPreferences sharedPreferences;
  final Uuid uuid;

  DeviceRepositoryImpl({
    required this.dio,
    required this.sharedPreferences,
    required this.uuid,
  });

  @override
  Future<Either<Failure, DeviceRegistrationStatus>> registerDevice() async {
    try {
      // 1. Get or Generate ID
      String? deviceId = sharedPreferences.getString('device_uuid');
      if (deviceId == null) {
        deviceId = uuid.v4();
        await sharedPreferences.setString('device_uuid', deviceId);
      }

      // 2. Get App Metadata
      final packageInfo = await PackageInfo.fromPlatform();
      final appVersion = packageInfo.version;
      String platform;
      if (kIsWeb) {
        platform = 'web';
      } else {
        platform = Platform.isAndroid
            ? 'android'
            : Platform.isIOS
                ? 'ios'
                : Platform.isWindows
                    ? 'windows'
                    : 'unknown';
      }

      // 3. Call API
      final response = await dio.post(
        ApiConstants.baseUrl + ApiConstants.registerDeviceEndpoint,
        data: {
          'device_uuid': deviceId,
          'platform': platform,
          'app_version': appVersion,
        },
      );

      if (response.statusCode == 200) {
        final data = response.data;
        // Persist for offline access
        await sharedPreferences.setString('license_status', data['status']);
        await sharedPreferences.setInt(
            'trial_days_remaining', data['days_remaining']);
        await sharedPreferences.setBool('is_pro', data['is_pro']);
        await sharedPreferences.setString(
            'trial_ends_at', data['trial_ends_at']);

        return Right(DeviceRegistrationStatusModel.fromJson(data));
      } else {
        throw ServerException(message: 'Server error: ${response.statusCode}');
      }
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<DeviceRegistrationStatus?> getLocalLicenseInfo() async {
    try {
      final status = sharedPreferences.getString('license_status');
      final days = sharedPreferences.getInt('trial_days_remaining');
      final isPro = sharedPreferences.getBool('is_pro');
      final trialEndsStr = sharedPreferences.getString('trial_ends_at');

      if (status != null &&
          days != null &&
          isPro != null &&
          trialEndsStr != null) {
        return DeviceRegistrationStatusModel(
          status: status,
          daysRemaining: days,
          isPro: isPro,
          trialEndsAt: DateTime.parse(trialEndsStr),
        );
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  @override
  Future<void> launchPaymentSession({required String planKey}) async {
    try {
      // 1. Get Device ID
      final deviceId = sharedPreferences.getString('device_uuid');
      if (deviceId == null) {
        throw Exception('Device UUID not found');
      }

      // 2. Detect Country (MVP: Use System Locale)
      // Note: This takes the configured country on the phone (e.g., 'US', 'CO').
      // If it fails, the backend will use the default (Global).
      final countryCode =
          PlatformDispatcher.instance.locale.countryCode ?? 'US';

      // 3. Call Backend
      final response = await dio.post(
        '${ApiConstants.baseUrl}/payments/create-session',
        data: {
          'device_uuid': deviceId,
          'country_code': countryCode,
          'product_key': planKey,
        },
      );

      // 4. Open Stripe
      if (response.statusCode == 200) {
        final checkoutUrl = response.data['checkout_url'];
        debugPrint('LAUNCHING PAYMENT: $checkoutUrl');
        if (checkoutUrl != null) {
          final uri = Uri.parse(checkoutUrl);
          if (await canLaunchUrl(uri)) {
            await launchUrl(uri, mode: LaunchMode.externalApplication);
          } else {
            debugPrint('Could not launch url: $checkoutUrl');
          }
        } else {
          debugPrint(
              'Checkout URL is null'); // Corrected from print('Could not launch $url');
        }
      }
    } catch (e) {
      // Fail silently or log
      debugPrint('Error launching payment session: $e');
    }
  }
}
