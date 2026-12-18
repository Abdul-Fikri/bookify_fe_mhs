part of 'review_bloc.dart';

abstract class ReviewEvent {}

class ReviewEventLoad extends ReviewEvent {
  ReviewEventLoad({required this.businessId, this.q});
  final int businessId;
  final String? q;
}

class MyReviewEventLoad extends ReviewEvent {
  MyReviewEventLoad({this.q});

  final String? q;
}
