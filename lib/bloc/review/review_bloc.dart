import 'package:bloc/bloc.dart';
import 'package:bookify_fe_mhs/models/review.dart';
import 'package:bookify_fe_mhs/services/api_client.dart';
import 'package:bookify_fe_mhs/services/review_service.dart';

part 'review_event.dart';
part 'review_state.dart';

class ReviewBloc extends Bloc<ReviewEvent, ReviewState> {
  ReviewBloc({ReviewService? service})
    : _service = service ?? ReviewService(),
      super(ReviewStateInitial()) {
    on<ReviewEventLoad>((event, emit) async {
      try {
        final reviews = await _service.getReviews(
          businessId: event.businessId,
          q: event.q,
        );
        _reviewsByBusiness[event.businessId] = reviews;

        final allReviews = _reviewsByBusiness.values.expand((e) => e).toList();
        emit(ReviewStateLoaded(allReviews, summaries: Map.of(_summaries)));
      } on ApiException catch (e) {
        emit(ReviewStateError(e.message));
      } catch (e) {
        emit(ReviewStateError(e.toString()));
      }
    });

    on<MyReviewEventLoad>((event, emit) async {
      emit(ReviewStateLoading());
      try {
        final reviews = await _service.getMyReviews(q: event.q);
        emit(ReviewStateLoaded(reviews, summaries: Map.of(_summaries)));
      } on ApiException catch (e) {
        emit(ReviewStateError(e.message));
      } catch (e) {
        emit(ReviewStateError(e.toString()));
      }
    });

    on<ReviewEventSave>((event, emit) async {
      try {
        emit(ReviewStateLoading());

        if (event.reviewId != null) {
          await _service.updateReview(
            reviewId: event.reviewId!,
            rating: event.rating,
            comment: event.comment,
          );
        } else {
          await _service.createReview(
            businessId: event.businessId,
            rating: event.rating,
            comment: event.comment,
          );
        }

        emit(ReviewStateSaved('Review saved successfully'));
      } on ApiException catch (e) {
        emit(ReviewStateError(e.message));
      } catch (e) {
        emit(ReviewStateError(e.toString()));
      }
    });

    on<ReviewEventDelete>((event, emit) async {
      emit(ReviewStateLoading());
      try {
        await _service.deleteReview(reviewId: event.id);
        emit(ReviewStateDeleted('Review berhasil dihapus'));
      } on ApiException catch (e) {
        emit(ReviewStateError(e.message));
      } catch (e) {
        emit(ReviewStateError(e.toString()));
      }
    });

    on<ReviewEventLoadSummary>((event, emit) async {
      try {
        final summary = await _service.getReviewSummary(
          businessId: event.businessId,
        );
        _summaries[event.businessId] = summary;

        final allReviews = _reviewsByBusiness.values.expand((e) => e).toList();
        emit(ReviewStateLoaded(allReviews, summaries: Map.of(_summaries)));
      } on ApiException {}
    });

    on<ReviewEventReply>((event, emit) async {
      try {
        final updatedReview = await _service.replyReview(
          reviewId: event.reviewId,
          ownerReply: event.ownerReply,
        );

        final list = List<Review>.from(
          _reviewsByBusiness[event.businessId] ?? [],
        );
        final idx = list.indexWhere((r) => r.id == event.reviewId);
        if (idx != -1) {
          list[idx] = updatedReview;
        }
        _reviewsByBusiness[event.businessId] = list;

        final allReviews = _reviewsByBusiness.values.expand((e) => e).toList();
        emit(ReviewStateLoaded(allReviews, summaries: Map.of(_summaries)));
      } on ApiException catch (e) {
        emit(ReviewStateError(e.message));
      } catch (e) {
        emit(ReviewStateError(e.toString()));
      }
    });
  }

  final ReviewService _service;
  final Map<int, List<Review>> _reviewsByBusiness = {};
  final Map<int, Map<String, dynamic>> _summaries = {};
}
