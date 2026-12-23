import 'package:dio/dio.dart';

import '../models/schedule.dart';
import '../models/paginated_response.dart';
import 'api_client.dart';

class ScheduleService {
  ScheduleService({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  Future<PaginatedResponse<Schedule>> getDayOff({
    required int businessId,
    int page = 1,
    int perPage = 20,
  }) async {
    try {
      final response = await _client.dio.get<dynamic>(
        '/businesses/$businessId/days-off',
        queryParameters: _client.paginationQuery(page: page, perPage: perPage),
      );

      final data = response.data;

      if (data is Map<String, dynamic>) {
        return PaginatedResponse.fromJson(data, Schedule.fromJson);
      }

      if (data is List<dynamic>) {
        final items = data
            .map((item) => Schedule.fromJson(item as Map<String, dynamic>))
            .toList();

        return PaginatedResponse(
          data: items,
          currentPage: 1,
          lastPage: 1,
          perPage: perPage,
          total: items.length,
        );
      }

      throw const FormatException('Format respons days-off tidak didukung.');
    } on DioException catch (e) {
      throw ApiException(_client.extractErrorMessage(e));
    }
  }

  Future<Schedule> postDayOff(int businessId, Schedule schedule) async {
    try {
      final response = await _client.dio.post<Map<String, dynamic>>(
        '/businesses/$businessId/days-off',
        data: schedule.toJson(),
      );

      return Schedule.fromJson(response.data ?? const {});
    } on DioException catch (e) {
      throw ApiException(_client.extractErrorMessage(e));
    }
  }

  Future<void> deleteDayOff(int businessId, int dayOffId) async {
    try {
      await _client.dio.delete('/businesses/$businessId/days-off/$dayOffId');
    } on DioException catch (e) {
      throw ApiException(_client.extractErrorMessage(e));
    }
  }
}
