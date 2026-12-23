part of 'notification_bloc.dart';

sealed class NotificationEvent {}

// 1. Ambil semua notifikasi (GET /notifications)
class NotificationEventLoadAll extends NotificationEvent {}

// 2. Ambil notifikasi belum dibaca (GET /notifications/unread)
class NotificationEventLoadUnread extends NotificationEvent {}

// 3. Tandai 1 notifikasi sudah dibaca (POST /notifications/{id}/read)
class NotificationEventMarkRead extends NotificationEvent {
  final int id;
  final bool onlyUnread;

  NotificationEventMarkRead({required this.id, this.onlyUnread = false});
}

// 4. Tandai semua notifikasi sudah dibaca (POST /notifications/read-all)
class NotificationEventMarkAllRead extends NotificationEvent {
  final bool onlyUnread;

  NotificationEventMarkAllRead({this.onlyUnread = false});
}
