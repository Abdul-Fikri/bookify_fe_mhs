import 'package:dio/dio.dart';

import '../models/business_hours.dart';
import 'api_client.dart';

class BusinessHoursService {
  BusinessHoursService({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  Future<List<BusinessHours>> getBusinessHours(int businessId) async {
    try {
      final response = await _client.dio.get<dynamic>(
        '/businesses/$businessId/business-hours',
      );

      final data = response.data;
      final list = data is Map<String, dynamic> ? data['data'] : data;

      if (list is List<dynamic>) {
        return list
            .map((item) => BusinessHours.fromJson(item as Map<String, dynamic>))
            .toList();
      }

      throw const FormatException(
        'Format respons business-hours tidak didukung.',
      );
    } on DioException catch (e) {
      throw ApiException(_client.extractErrorMessage(e));
    }
  }

  Future<void> updateBusinessHours(
    int businessId,
    List<BusinessHours> hours,
  ) async {
    try {
      await _client.dio.put(
        '/businesses/$businessId/business-hours',
        data: {'hours': hours.map((h) => h.toJson()).toList()},
      );
    } on DioException catch (e) {
      throw ApiException(_client.extractErrorMessage(e));
    }
  }
}
