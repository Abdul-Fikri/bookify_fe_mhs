import 'dart:async';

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

  Future<Review> getReviewById({required int reviewId}) async {
    try {
      final response = await _client.dio.get<Map<String, dynamic>>(
        '/reviews/$reviewId',
      );

      return Review.fromJson(response.data ?? {});
    } on DioException catch (e) {
      throw ApiException(_client.extractErrorMessage(e));
    }
  }

  Future<Review> createReview({
    required int businessId,
    required int rating,
    required String comment,
  }) async {
    try {
      final response = await _client.dio.post<Map<String, dynamic>>(
        '/businesses/$businessId/reviews',
        data: {'rating': rating, 'comment': comment},
      );

      return Review.fromJson(response.data ?? {});
    } on DioException catch (e) {
      throw ApiException(_client.extractErrorMessage(e));
    }
  }

  Future<Review> updateReview({
    required int reviewId,
    required int rating,
    required String comment,
  }) async {
    try {
      final response = await _client.dio.put<Map<String, dynamic>>(
        '/reviews/$reviewId',
        data: {'rating': rating, 'comment': comment},
      );

      return Review.fromJson(response.data ?? {});
    } on DioException catch (e) {
      throw ApiException(_client.extractErrorMessage(e));
    }
  }

  Future<void> deleteReview({required int reviewId}) async {
    try {
      await _client.dio.delete('/reviews/$reviewId');
    } on DioException catch (e) {
      throw ApiException(_client.extractErrorMessage(e));
    }
  }

  Future<Map<String, dynamic>> getReviewSummary({
    required int businessId,
  }) async {
    try {
      final response = await _client.dio.get<Map<String, dynamic>>(
        '/businesses/$businessId/reviews/summary',
      );

      return response.data ?? {};
    } on DioException catch (e) {
      throw ApiException(_client.extractErrorMessage(e));
    }
  }

  Future<Review> replyReview({
    required int reviewId,
    required String ownerReply,
  }) async {
    try {
      final response = await _client.dio.post<Map<String, dynamic>>(
        '/reviews/$reviewId/reply',
        data: {'owner_reply': ownerReply},
      );

      return Review.fromJson(response.data ?? {});
    } on DioException catch (e) {
      throw ApiException(_client.extractErrorMessage(e));
    }
  }
}
