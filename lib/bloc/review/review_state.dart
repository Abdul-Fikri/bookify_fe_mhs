part of 'review_bloc.dart';

abstract class ReviewState {}

class ReviewStateInitial extends ReviewState {}

class ReviewStateLoading extends ReviewState {}

class ReviewStateLoaded extends ReviewState {
  ReviewStateLoaded(this.reviews);

  final List<Review> reviews;
}

class ReviewStateError extends ReviewState {
  ReviewStateError(this.message);

  final String message;
}
