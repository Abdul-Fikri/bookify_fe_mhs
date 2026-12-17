part of 'review_bloc.dart';

abstract class ReviewState {}

class ReviewStateInitial extends ReviewState {}

class ReviewStateLoading extends ReviewState {}

class ReviewStateError extends ReviewState {
  ReviewStateError(this.message);

  final String message;
}
