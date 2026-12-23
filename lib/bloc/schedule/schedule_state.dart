part of 'schedule_bloc.dart';

abstract class ScheduleState {}

class ScheduleStateInitial extends ScheduleState {}

class ScheduleStateLoading extends ScheduleState {}

class ScheduleStateLoaded extends ScheduleState {
  ScheduleStateLoaded(this.result);

  final PaginatedResponse<Schedule> result;
}

class ScheduleStateSaved extends ScheduleState {
  final String message;

  ScheduleStateSaved(this.message);
}

class ScheduleStateDeleted extends ScheduleState {
  final String message;

  ScheduleStateDeleted(this.message);
}

class ScheduleStateError extends ScheduleState {
  ScheduleStateError(this.message);

  final String message;
}
