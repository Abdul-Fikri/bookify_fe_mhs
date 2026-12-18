part of 'review_bloc.dart';

abstract class ReviewEvent {}

class ReviewEventLoad extends ReviewEvent {
  ReviewEventLoad({required this.business, this.q});
  final dynamic business;
  final String? q;
}

class MyReviewEventLoad extends ReviewEvent {
  MyReviewEventLoad({this.q});

  final String? q;
}
