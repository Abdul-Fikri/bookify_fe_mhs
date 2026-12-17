import 'package:dio/dio.dart';

import '../models/user.dart';
import 'api_client.dart';

class AuthException extends ApiException {
  AuthException(super.message);
}

class AuthService {
  AuthService({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  Future<String?> getToken() => _client.getToken();

  Future<bool> hasToken() => _client.hasToken();

  Future<void> clearToken() => _client.clearToken();

  Future<TokenResponse> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final response = await _client.dio.post<Map<String, dynamic>>(
        '/auth/register',
        data: {
          'name': name,
          'email': email,
          'password': password,
        },
      );
      final result = TokenResponse.fromJson(response.data!);
      await _client.saveToken(result.token);
      return result;
    } on DioException catch (e) {
      throw AuthException(_client.extractErrorMessage(e));
    }
  }

  Future<TokenResponse> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _client.dio.post<Map<String, dynamic>>(
        '/auth/login',
        data: {
          'email': email,
          'password': password,
        },
      );
      final result = TokenResponse.fromJson(response.data!);
      await _client.saveToken(result.token);
      return result;
    } on DioException catch (e) {
      throw AuthException(_client.extractErrorMessage(e));
    }
  }

  Future<void> logout() async {
    try {
      await _client.dio.post<void>('/auth/logout');
    } on DioException catch (e) {
      if (e.response?.statusCode != 401) {
        throw AuthException(_client.extractErrorMessage(e));
      }
    } finally {
      await _client.clearToken();
    }
  }

  Future<ForgotPasswordResponse> forgotPassword({required String email}) async {
    try {
      final response = await _client.dio.post<Map<String, dynamic>>(
        '/auth/forgot-password',
        data: {'email': email},
      );
      return ForgotPasswordResponse.fromJson(response.data ?? const {});
    } on DioException catch (e) {
      throw AuthException(_client.extractErrorMessage(e));
    }
  }

  Future<User?> resetPassword({
    required String email,
    required String token,
    required String password,
    required String passwordConfirmation,
  }) async {
    try {
      final response = await _client.dio.post<dynamic>(
        '/auth/reset-password',
        data: {
          'email': email,
          'token': token,
          'password': password,
          'password_confirmation': passwordConfirmation,
        },
      );
      if (response.data is Map<String, dynamic>) {
        return User.fromJson(response.data as Map<String, dynamic>);
      }
      return null;
    } on DioException catch (e) {
      throw AuthException(_client.extractErrorMessage(e));
    }
  }

  Future<bool> checkResetToken({required String token}) async {
    try {
      final response = await _client.dio.get<Map<String, dynamic>>(
        '/auth/reset-password/$token',
      );
      return response.statusCode == 200;
    } on DioException catch (e) {
      throw AuthException(_client.extractErrorMessage(e));
    }
  }

  Future<User> getMe() async {
    try {
      final response = await _client.dio.get<Map<String, dynamic>>('/me');
      if (response.data == null) {
        throw AuthException('Data pengguna tidak ditemukan.');
      }
      return User.fromJson(response.data!);
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        await _client.clearToken();
      }
      throw AuthException(_client.extractErrorMessage(e));
    }
  }

  Future<User> updateProfile({required String name}) async {
    try {
      final response = await _client.dio.put<Map<String, dynamic>>(
        '/me',
        data: {'name': name},
      );
      return User.fromJson(response.data!);
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        await _client.clearToken();
      }
      throw AuthException(_client.extractErrorMessage(e));
    }
  }

  Future<void> changePassword({
    required String currentPassword,
    required String password,
    required String passwordConfirmation,
  }) async {
    try {
      await _client.dio.put<void>(
        '/me/password',
        data: {
          'current_password': currentPassword,
          'password': password,
          'password_confirmation': passwordConfirmation,
        },
      );
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        await _client.clearToken();
      }
      throw AuthException(_client.extractErrorMessage(e));
    }
  }
}
