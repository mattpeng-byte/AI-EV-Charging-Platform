import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/network/api_client.dart';
import '../../../../shared/models/user_model.dart';

class AuthRepository {
  final Dio _dio;

  AuthRepository(this._dio);

  Future<UserModel> registerUser({
    required String uid,
    required String name,
    required String phone,
    required String carModel,
    required double batteryCapacityKwh,
    required String connectorType,
  }) async {
    final response = await _dio.post(
      '${AppConstants.baseUrl}/users/register',
      data: {
        'uid': uid,
        'name': name,
        'phone': phone,
        'car_model': carModel,
        'battery_capacity_kwh': batteryCapacityKwh,
        'connector_type': connectorType,
      },
    );
    return UserModel.fromJson(response.data as Map<String, dynamic>);
  }

  Future<UserModel?> getProfile(String uid) async {
    try {
      final response =
          await _dio.get('${AppConstants.baseUrl}/users/$uid');
      return UserModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) return null;
      rethrow;
    }
  }

  Future<UserModel> updateProfile(UserModel user) async {
    final response = await _dio.put(
      '${AppConstants.baseUrl}/users/${user.uid}',
      data: user.toJson(),
    );
    return UserModel.fromJson(response.data as Map<String, dynamic>);
  }

  /// Verify LinkedIn token and mark user as AI-professionally verified.
  Future<bool> verifyLinkedIn({
    required String uid,
    required String linkedInToken,
  }) async {
    final response = await _dio.post(
      '${AppConstants.baseUrl}/users/$uid/linkedin-verify',
      data: {'linkedin_token': linkedInToken},
    );
    return response.data['verified'] as bool;
  }

  Future<void> updateFcmToken({
    required String uid,
    required String fcmToken,
  }) async {
    await _dio.patch(
      '${AppConstants.baseUrl}/users/$uid/fcm-token',
      data: {'fcm_token': fcmToken},
    );
  }
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(ref.read(dioProvider));
});
