import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiException implements Exception {
  ApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

class ApiClient {
  ApiClient({Dio? dio}) : dio = dio ?? _createDio() {
    this.dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await getToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (e, handler) {
          debugPrint(
            '[API ERROR] ${e.requestOptions.method} ${e.requestOptions.uri} '
            '| status=${e.response?.statusCode} '
            '| type=${e.type} '
            '| data=${e.response?.data} '
            '| message=${e.message}',
          );
          handler.next(e);
        },
      ),
    );
  }

  static const _tokenKey = 'auth_token';
  final Dio dio;

  static String resolveBaseUrl() {
    const customUrl = String.fromEnvironment('API_BASE_URL');
    if (customUrl.isNotEmpty) {
      return customUrl;
    }

    // const port = String.fromEnvironment('API_PORT', defaultValue: '8010');
    if (kIsWeb) {
      return 'https://finishing-quality-fig-proper.trycloudflare.com/api/v1';
    }
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'https://finishing-quality-fig-proper.trycloudflare.com/api/v1';
    }
    return 'https://finishing-quality-fig-proper.trycloudflare.com/api/v1';
  }

  static Dio _createDio() {
    return Dio(
      BaseOptions(
        baseUrl: resolveBaseUrl(),
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        headers: const {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ),
    );
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  Future<bool> hasToken() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  Map<String, dynamic> paginationQuery({
    int page = 1,
    int perPage = 20,
    Map<String, dynamic>? extra, // contoh:  extra: {'q': search, 'city': city},
  }) {
    return {
      'page': page,
      'per_page': perPage,
      if (extra != null)
        ...extra..removeWhere((key, value) => value == null || value == ''),
    };
  }

  Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  }

  String extractErrorMessage(DioException e) {
    final statusCode = e.response?.statusCode;
    final data = e.response?.data;

    if (statusCode == 401) {
      return 'Sesi berakhir atau tidak valid. Silakan login kembali.';
    }
    if (statusCode == 403) {
      return 'Anda tidak memiliki akses untuk melakukan aksi ini.';
    }
    if (statusCode == 404) {
      return 'Data tidak ditemukan.';
    }
    if (statusCode == 429) {
      return 'Terlalu banyak percobaan. Silakan coba lagi beberapa saat lagi.';
    }

    if (data is Map<String, dynamic>) {
      final errors = data['errors'];
      if (errors is Map<String, dynamic> && errors.isNotEmpty) {
        final firstEntry = errors.entries.first;
        final firstValue = firstEntry.value;
        if (firstValue is List && firstValue.isNotEmpty) {
          return _translateErrorMessage(
            firstValue.first.toString(),
            field: firstEntry.key,
          );
        }
      }
      final message = data['message'];
      if (message != null && message.toString().isNotEmpty) {
        return _translateErrorMessage(message.toString());
      }
    }

    if (e.type == DioExceptionType.connectionError ||
        e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.sendTimeout) {
      return 'Tidak dapat terhubung ke server (${dio.options.baseUrl}).';
    }

    return 'Terjadi kesalahan pada server. Silakan coba lagi.';
  }

  String _translateErrorMessage(String raw, {String? field}) {
    final lower = raw.toLowerCase().trim();
    final fieldLabel = _fieldLabel(field);

    if (lower.contains('credentials do not match')) {
      return 'Email atau password tidak sesuai.';
    }
    if (lower.contains('current password is incorrect')) {
      return 'Password saat ini tidak sesuai.';
    }
    if (lower.contains('already been taken') ||
        lower.contains('already exists')) {
      return '$fieldLabel sudah terdaftar.';
    }
    if (lower.contains('is required') || lower.contains('must not be empty')) {
      return '$fieldLabel wajib diisi.';
    }
    if (lower.contains('valid email') || lower.contains('must be an email')) {
      return 'Format email tidak valid.';
    }
    if (lower.contains('at least') || lower.contains('minimum')) {
      final match = RegExp(r'(\d+)').firstMatch(lower);
      final minLen = match?.group(1) ?? '8';
      return '$fieldLabel minimal $minLen karakter.';
    }
    if (lower.contains('greater than') || lower.contains('at most')) {
      final match = RegExp(r'(\d+)').firstMatch(lower);
      final maxLen = match?.group(1) ?? '255';
      return '$fieldLabel maksimal $maxLen karakter.';
    }
    if (lower.contains('confirmation') || lower.contains('does not match')) {
      return 'Konfirmasi password tidak cocok.';
    }
    if (lower.contains('invalid') && lower.contains('token')) {
      return 'Token reset password tidak valid atau sudah kedaluwarsa.';
    }
    if (lower.contains('expired')) {
      return 'Token sudah kedaluwarsa. Silakan minta ulang.';
    }
    if (lower.contains('too many')) {
      return 'Terlalu banyak percobaan. Silakan tunggu sebentar.';
    }
    if (lower.contains('not found')) {
      return 'Data tidak ditemukan.';
    }

    return raw;
  }

  String _fieldLabel(String? field) {
    switch (field) {
      case 'name':
        return 'Nama';
      case 'email':
        return 'Email';
      case 'password':
        return 'Password';
      case 'current_password':
        return 'Password saat ini';
      case 'password_confirmation':
        return 'Konfirmasi password';
      case 'token':
        return 'Token';
      case 'rating':
        return 'Rating';
      default:
        return 'Data';
    }
  }
}
