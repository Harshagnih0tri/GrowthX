import 'package:dio/dio.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/storage/token_storage.dart';
import '../models/login_request.dart';
import '../models/login_response.dart';
import '../models/register_request.dart';

class AuthRepository {
  final Dio _dio = ApiClient.dio;

  Future<LoginResponse> login(LoginRequest request) async {
    try {
      final response = await _dio.post(
        "/auth/login",
        data: request.toJson(),
      );

      final loginResponse = LoginResponse.fromJson(response.data);
      await TokenStorage.saveToken(loginResponse.accessToken);
      return loginResponse;
    } on DioException catch (e) {
      throw Exception(_errorMessage(e));
    }
  }

  /// Opens a temporary account with sample data, no sign-up needed.
  Future<LoginResponse> startDemo() async {
    try {
      final response = await _dio.post("/auth/demo");

      final loginResponse = LoginResponse.fromJson(response.data);
      await TokenStorage.saveToken(loginResponse.accessToken);
      return loginResponse;
    } on DioException catch (e) {
      throw Exception(_errorMessage(e));
    }
  }

  /// Creates the account, then immediately logs in with the same
  /// credentials. The backend's /auth/register only returns the created
  /// user (no token), so a real sign-up-and-land-signed-in flow needs
  /// this second call.
  Future<LoginResponse> register(RegisterRequest request) async {
    try {
      await _dio.post(
        "/auth/register",
        data: request.toJson(),
      );
    } on DioException catch (e) {
      throw Exception(_errorMessage(e));
    }

    return login(
      LoginRequest(email: request.email, password: request.password),
    );
  }

  String _errorMessage(DioException e) {
    final data = e.response?.data;
    if (data is Map && data['detail'] != null) {
      final detail = data['detail'];
      if (detail is String) return detail;
      if (detail is List && detail.isNotEmpty) {
        final first = detail.first;
        if (first is Map && first['msg'] != null) {
          return first['msg'].toString();
        }
      }
    }
    return ApiException.fromDio(e);
  }
}
