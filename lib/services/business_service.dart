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
      return PaginatedResponse.fromJson(response.data!, Business.fromJson);
    } on DioException catch (e) {
      throw ApiException(_client.extractErrorMessage(e));
    }
  }

  Future<Business> postBusiness(Business business) async {
    try{
      final response = await _client.dio.post<Map<String, dynamic>>(
        '/businesses',
        data: business.toJson(),
      );
      return Business.fromJson(response.data ?? const {});
    } on DioException catch (e) {
      throw ApiException(_client.extractErrorMessage(e));
    }
  }

  // Future<Business> updateBusiness({required String id}) async {
  //   try{
  //     final response = await _client.dio.post<Map<String, dynamic>>(
  //       '/businesses',
  //       data: business.toJson(),
  //     );
  //     return Business.fromJson(response.data ?? const {});
  //   } on DioException catch (e) {
  //     throw ApiException(_client.extractErrorMessage(e));
  //   }
  // }
}
