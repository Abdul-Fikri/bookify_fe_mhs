part of 'notification_bloc.dart';

abstract class NotificationState {}

class NotificationStateInitial extends NotificationState {}

class NotificationStateLoading extends NotificationState {}

class NotificationStateLoaded extends NotificationState {
  final List<model.Notification> list;
  final bool onlyUnread;

  NotificationStateLoaded({required this.list, required this.onlyUnread});
}

class NotificationStateSaved extends NotificationState {
  final String message;

  NotificationStateSaved(this.message);
}

class NotificationStateError extends NotificationState {
  final String message;

  NotificationStateError(this.message);
}
