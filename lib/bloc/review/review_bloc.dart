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
        emit(ReviewStateLoading());
        final reviews = await _service.getReviews(
          business: event.business,
          q: event.q,
        );
        emit(ReviewStateLoaded(reviews));
      } on ApiException catch (e) {
        emit(ReviewStateError(e.message));
      } catch (e) {
        emit(ReviewStateError(e.toString()));
      }
    });
    on<MyReviewEventLoad>((event, emit) async {
      try {
        emit(ReviewStateLoading());
        final reviews = await _service.getMyReviews(q: event.q);
        emit(ReviewStateLoaded(reviews));
      } on ApiException catch (e) {
        emit(ReviewStateError(e.message));
      } catch (e) {
        emit(ReviewStateError(e.toString()));
      }
    });
  }

  final ReviewService _service;
}
