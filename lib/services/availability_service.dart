import 'package:dio/dio.dart';

import 'api_client.dart';

class AvailabilityService {
  AvailabilityService({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  Future<List<String>> getAvailability({
    required int businessId,
    required int serviceId,
    required String date,
  }) async {
    try {
      final response = await _client.dio.get<dynamic>(
        '/businesses/$businessId/availability',
        queryParameters: {'service_id': serviceId, 'date': date},
      );

      final data = response.data;
      if (data is List<dynamic>) {
        return data.map((item) => item.toString()).toList();
      }

      throw const FormatException(
        'Format respons availability tidak didukung.',
      );
    } on DioException catch (e) {
      throw ApiException(_client.extractErrorMessage(e));
    }
  }
}
