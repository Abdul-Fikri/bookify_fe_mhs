import 'package:bookify_fe_mhs/models/review.dart';
import 'package:dio/dio.dart';

import 'api_client.dart';

class ReviewService {
  ReviewService({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  Future<List<Review>> getReviews({required int businessId, String? q}) async {
    try {
      final query = q?.trim();
      final response = await _client.dio.get<List<dynamic>>(
        '/businesses/$businessId/reviews',
        queryParameters: {if (query != null && query.isNotEmpty) 'q': query},
      );
      final data = response.data ?? [];
      return data
          .map((item) => Review.fromJson(item as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiException(_client.extractErrorMessage(e));
    }
  }

  Future<List<Review>> getMyReviews({String? q}) async {
    try {
      final query = q?.trim();
      final response = await _client.dio.get<List<dynamic>>(
        '/my/reviews',
        queryParameters: {if (query != null && query.isNotEmpty) 'q': query},
      );
      final data = response.data ?? [];
      return data
          .map((item) => Review.fromJson(item as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiException(_client.extractErrorMessage(e));
    }
  }
}
