import 'package:bloc/bloc.dart';
import 'package:bookify_fe_mhs/models/review.dart';
import 'package:bookify_fe_mhs/services/review_service.dart';

part 'review_event.dart';
part 'review_state.dart';

class ReviewBloc extends Bloc<ReviewEvent, ReviewState> {
  ReviewBloc({ReviewService? service})
    : _service = service ?? ReviewService(),
      super(ReviewStateInitial()) {
    on<ReviewEventLoad>((event, emit) async {
      emit(ReviewStateLoading());
      try {
        final reviews = await _service.getReviews(
          businessId: event.businessId,
          q: event.q,
        );
        emit(ReviewStateLoaded(reviews));
      } catch (e) {
        emit(ReviewStateError(e.toString()));
      }
    });

    on<MyReviewEventLoad>((event, emit) async {
      emit(ReviewStateLoading());
      try {
        final reviews = await _service.getMyReviews(q: event.q);
        emit(ReviewStateLoaded(reviews));
      } catch (e) {
        emit(ReviewStateError(e.toString()));
      }
    });
  }

  final ReviewService _service;
}
