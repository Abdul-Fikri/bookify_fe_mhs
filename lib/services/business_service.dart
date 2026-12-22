import 'package:dio/dio.dart';

import '../models/business.dart';
import '../models/paginated_response.dart';
import 'api_client.dart';

class BusinessService {
  BusinessService({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  Future<PaginatedResponse<Business>> getBusinesses({
    int page = 1,
    int perPage = 20,
    String? q,
    String? city,
  }) async {
    try {
      final response = await _client.dio.get<Map<String, dynamic>>(
        '/businesses',
        queryParameters: _client.paginationQuery(
          page: page,
          perPage: perPage,
          extra: {'q': q, 'city': city},
        ),
      );
      print(response.data);
      return PaginatedResponse.fromJson(response.data!, Business.fromJson);
    } on DioException catch (e) {
      throw ApiException(_client.extractErrorMessage(e));
    }
  }

  Future<Business> getBusinessDetail(int id) async {
    try {
      final response = await _client.dio.get<Map<String, dynamic>>(
        '/businesses/$id',
      );
      return Business.fromJson(response.data ?? const {});
    } on DioException catch (e) {
      throw ApiException(_client.extractErrorMessage(e));
    }
  }

  Future<Business> postBusiness(Business business) async {
    try {
      final response = await _client.dio.post<Map<String, dynamic>>(
        '/businesses',
        data: business.toJson(),
      );
      return Business.fromJson(response.data ?? const {});
    } on DioException catch (e) {
      throw ApiException(_client.extractErrorMessage(e));
    }
  }

  Future<Business> updateBusiness({
    required Business business,
    required String id,
  }) async {
    try {
      final response = await _client.dio.put<Map<String, dynamic>>(
        '/businesses/$id',
        data: business.toJson(),
      );
      return Business.fromJson(response.data ?? const {});
    } on DioException catch (e) {
      throw ApiException(_client.extractErrorMessage(e));
    }
  }

  Future<String> deleteBusiness({required String id}) async {
    try {
      final response = await _client.dio.delete<Map<String, dynamic>>(
        '/businesses/$id',
      );
      return response.data?['message']?.toString() ?? 'delete data success';
    } on DioException catch (e) {
      throw ApiException(_client.extractErrorMessage(e));
    }
  }
}
