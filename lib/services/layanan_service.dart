import 'package:dio/dio.dart';

import '../models/layanan.dart';
import '../models/paginated_response.dart';
import 'api_client.dart';
import 'business_service.dart';

class LayananService {
  LayananService({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  Future<PaginatedResponse<Layanan>> getLayanan({
    required int businessId,
    int page = 1,
    int perPage = 20,
    String? q,
  }) async {
    try {
      final response = await _client.dio.get<dynamic>(
        '/businesses/$businessId/services',
        queryParameters: _client.paginationQuery(
          page: page,
          perPage: perPage,
          extra: {if (q != null && q.isNotEmpty) 'q': q},
        ),
      );

      final data = response.data;

      if (data is Map<String, dynamic>) {
        return PaginatedResponse.fromJson(data, Layanan.fromJson);
      }

      if (data is List<dynamic>) {
        final services = data
            .map((item) => Layanan.fromJson(item as Map<String, dynamic>))
            .toList();

        return PaginatedResponse(
          data: services,
          currentPage: 1,
          lastPage: 1,
          perPage: perPage,
          total: services.length,
        );
      }

      throw const FormatException('Format respons layanan tidak didukung.');
    } on DioException catch (e) {
      throw ApiException(_client.extractErrorMessage(e));
    }
  }

  Future<PaginatedResponse<Layanan>> getAllLayananPaginated({
    int page = 1,
    int perPage = 20,
    String? q,
  }) async {
    final businessService = BusinessService(client: _client);
    final businesses = <Layanan>[];

    var businessPage = 1;
    var hasMore = true;

    while (hasMore) {
      final result = await businessService.getBusinesses(page: businessPage);

      final services = await Future.wait(
        result.data.map((business) => _getAllForBusiness(business.id, q: q)),
      );

      businesses.addAll(services.expand((items) => items));
      hasMore = result.hasMore;
      businessPage++;
    }

    final lastPage = (businesses.length / perPage).ceil().clamp(1, 999999);
    final currentPage = page.clamp(1, lastPage);
    final start = (currentPage - 1) * perPage;

    return PaginatedResponse(
      data: businesses.skip(start).take(perPage).toList(),
      currentPage: currentPage,
      lastPage: lastPage,
      perPage: perPage,
      total: businesses.length,
    );
  }

  Future<List<Layanan>> _getAllForBusiness(int businessId, {String? q}) async {
    final firstPage = await getLayanan(businessId: businessId, q: q);

    final services = List<Layanan>.from(firstPage.data);

    for (var page = 2; page <= firstPage.lastPage; page++) {
      final result = await getLayanan(businessId: businessId, page: page, q: q);

      services.addAll(result.data);
    }

    return services;
  }

  Future<Layanan> postLayanan(int businessId, Layanan layanan) async {
    try {
      final response = await _client.dio.post<dynamic>(
        '/businesses/$businessId/services',
        data: layanan.toJson(),
      );

      final raw = response.data;
      if (raw is Map<String, dynamic>) {
        final nested = raw['data'];
        if (nested is Map<String, dynamic>) {
          return Layanan.fromJson(nested);
        }
        return Layanan.fromJson(raw);
      }

      throw const FormatException(
        'Format respons post layanan tidak didukung.',
      );
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      final body = e.response?.data;
      throw ApiException(
        '${_client.extractErrorMessage(e)} (HTTP ${status ?? '-'}): $body',
      );
    }
  }

  Future<Layanan> updateLayanan(int businessId, Layanan layanan) async {
    try {
      final response = await _client.dio.put<dynamic>(
        '/businesses/$businessId/services/${layanan.id}',
        data: layanan.toJson(),
      );

      final raw = response.data;

      if (raw is Map<String, dynamic>) {
        final nested = raw['data'];

        if (nested is Map<String, dynamic>) {
          return Layanan.fromJson(nested);
        }

        return Layanan.fromJson(raw);
      }

      throw const FormatException(
        'Format respons update layanan tidak didukung.',
      );
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      final body = e.response?.data;

      throw ApiException(
        '${_client.extractErrorMessage(e)} (HTTP ${status ?? '-'}): $body',
      );
    }
  }

  Future<void> deleteLayanan(int businessId, String serviceId) async {
    try {
      await _client.dio.delete<dynamic>(
        '/businesses/$businessId/services/$serviceId',
      );
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      final body = e.response?.data;

      throw ApiException(
        '${_client.extractErrorMessage(e)} (HTTP ${status ?? '-'}): $body',
      );
    }
  }
}
