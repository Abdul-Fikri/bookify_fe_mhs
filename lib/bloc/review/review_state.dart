part of 'review_bloc.dart';

abstract class ReviewState {}

class ReviewStateInitial extends ReviewState {}

class ReviewStateLoading extends ReviewState {}

final class ReviewStateSaved extends ReviewState {
  final String message;

  ReviewStateSaved(this.message);
}

final class ReviewStateUpdated extends ReviewState {
  final String message;

  ReviewStateUpdated(this.message);
}

final class ReviewStateDeleted extends ReviewState {
  final String message;

  ReviewStateDeleted(this.message);
}

class ReviewStateError extends ReviewState {
  ReviewStateError(this.message);

  final String message;
}

class ReviewStateLoaded extends ReviewState {
  ReviewStateLoaded(this.reviews, {this.summaries = const {}});

  final List<Review> reviews;
  final Map<int, Map<String, dynamic>> summaries;

  ReviewStateLoaded copyWith({
    List<Review>? reviews,
    Map<int, Map<String, dynamic>>? summaries,
  }) {
    return ReviewStateLoaded(
      reviews ?? this.reviews,
      summaries: summaries ?? this.summaries,
    );
  }
}
