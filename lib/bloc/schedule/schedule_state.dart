part of 'schedule_bloc.dart';

abstract class ScheduleState {}

class ScheduleStateInitial extends ScheduleState {}

class ScheduleStateLoading extends ScheduleState {}

class ScheduleStateError extends ScheduleState {
  ScheduleStateError(this.message);

  final String message;
}
