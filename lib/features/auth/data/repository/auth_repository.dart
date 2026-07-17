import 'dart:convert';

import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/auth/data/models/profile_request.dart';
import 'package:shwebo2d_v2/features/auth/data/models/profile_resp.dart';
import 'package:shwebo2d_v2/features/auth/data/models/register_request.dart';

class AuthRepository {
  final DioClient dioClient;
  AuthRepository({required this.dioClient});

  // 1. Login API
  Future<LoginResp> login({
    required String phone,
    required String password,
  }) async {
    try {
      var map = {"phone": phone, "password": password};

      final version = await PackageInfoUtils.appVersion;
      final dInfo = await DeviceInfoUtils.getDeviceInfo();
      final fcmToken = await SpServices.fcmToken;
      map['device_id'] = dInfo.udid;
      map['fcm_token'] = fcmToken ?? "";
      map['user_agent'] =
          "beo v$version ${dInfo.osPlatform} ${dInfo.osVersion} + ${dInfo.model} + ${dInfo.userAgent}";

      final response = await dioClient.post(
        ApiConstants.login,
        data: jsonEncode(map),
      );

      // Success API
      return LoginResp.fromJson(response.data);
    } catch (e) {
      // DioClient ကနေ လာတဲ့ Custom Error တွေကို ပြန်ပစ်ထုတ်
      rethrow;
    }
  }

  // 2. Register API Call (api/register)
  Future<ErrorResp> register({required AuthRequestParam request}) async {
    try {
      final response = await dioClient.post(
        ApiConstants.register,
        data: jsonEncode(request.toJson()),
      );
      return ErrorResp.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  // 3. Forgot Password API Call (api/forgot-password)
  Future<ErrorResp> forgotPassword({required AuthRequestParam request}) async {
    try {
      final response = await dioClient.post(
        ApiConstants.forget,
        data: jsonEncode(request.toJson()),
      );
      return ErrorResp.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  // 4. Profile Data API Call (api/profile)
  Future<ProfileResp> profile() async {
    try {
      final response = await dioClient.post(
        ApiConstants.profile,
        data: jsonEncode({'status': 'view'}),
      );
      return ProfileResp.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  // 5. Change Pwd API Call (api/profile)
  Future<ErrorResp> updateProfile({required ProfileRequest request}) async {
    try {
      final response = await dioClient.post(
        ApiConstants.profile,
        data: jsonEncode(request.toJson()),
      );
      return ErrorResp.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }
}
