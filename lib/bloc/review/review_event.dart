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

class ReviewEventSave extends ReviewEvent {
  final int? reviewId;
  final int businessId;
  final int rating;
  final String comment;

  ReviewEventSave({
    this.reviewId,
    required this.businessId,
    required this.rating,
    required this.comment,
  });
}

class ReviewEventUpdate extends ReviewEvent {
  final int id;
  final Map<String, dynamic> payload;
  ReviewEventUpdate(this.id, this.payload);
}

final class ReviewEventDelete extends ReviewEvent {
  final int id;
  ReviewEventDelete(this.id);
}

class ReviewEventLoadSummary extends ReviewEvent {
  ReviewEventLoadSummary({required this.businessId});

  final int businessId;
}

class ReviewEventReply extends ReviewEvent {
  ReviewEventReply({
    required this.reviewId,
    required this.businessId,
    required this.ownerReply,
  });

  final int reviewId;
  final int businessId;
  final String ownerReply;
}
