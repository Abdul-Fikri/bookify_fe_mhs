class Notification {
  int? id;
  int? userId;
  String? type;
  String? title;
  String? message;
  String? data;
  DateTime? readAt;
  DateTime? createdAt;
  DateTime? updatedAt;

  Notification({
    this.id,
    this.userId,
    this.type,
    this.title,
    this.message,
    this.data,
    this.readAt,
    this.createdAt,
    this.updatedAt,
  });

  // Sudah dibaca jika readAt ada isinya (tidak null)
  bool get isRead => readAt != null;

  factory Notification.fromJson(Map<String, dynamic> json) => Notification(
    id: num.tryParse('${json['id']}')?.toInt(),
    userId: num.tryParse('${json['user_id']}')?.toInt(),
    type: json['type']?.toString(),
    title: json['title']?.toString() ?? json['tittle']?.toString(),
    message: json['message']?.toString(),
    data: json['data']?.toString(),
    readAt: DateTime.tryParse(json['read_at'] as String? ?? ''),
    createdAt: DateTime.tryParse(json['created_at'] as String? ?? ''),
    updatedAt: DateTime.tryParse(json['updated_at'] as String? ?? ''),
  );

  Map<String, dynamic> toJson() => {
    'user_id': userId,
    'type': type,
    'title': title,
    'message': message,
    'data': data,
  };
}
