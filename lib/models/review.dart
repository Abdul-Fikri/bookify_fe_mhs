class Review {
  const Review({
    required this.id,
    required this.businessId,
    required this.userId,
    required this.rating,
    required this.comment,
    this.userName,
    this.businessName,
    this.businessCity,
    this.ownerReply,
    this.ownerRepliedAt,
    required this.createdAt,
    required this.updatedAt,
  });

  final int id;
  final int businessId;
  final int userId;
  final int rating;
  final String comment;
  final String? userName;
  final String? businessName;
  final String? businessCity;
  final String? ownerReply;
  final String? ownerRepliedAt;
  final String createdAt;
  final String updatedAt;

  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      id: (json['id'] as num?)?.toInt() ?? 0,
      businessId: (json['business_id'] as num?)?.toInt() ?? 0,
      userId: (json['user_id'] as num?)?.toInt() ?? 0,
      rating: (json['rating'] as num?)?.toInt() ?? 0,
      comment: json['comment']?.toString() ?? '',
      userName: json['user']?['name']?.toString(),
      businessName: json['business']?['name']?.toString(),
      businessCity: json['business']?['city']?.toString(),
      ownerReply: json['owner_reply']?.toString(),
      ownerRepliedAt: json['owner_replied_at']?.toString(),
      createdAt: json['created_at']?.toString() ?? '',
      updatedAt: json['updated_at']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'rating': rating,
      'comment': comment,
      if (ownerReply != null) 'owner_reply': ownerReply,
      if (ownerRepliedAt != null) 'owner_replied_at': ownerRepliedAt,
    };
  }
}