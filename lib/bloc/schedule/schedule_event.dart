part of 'schedule_bloc.dart';

abstract class ScheduleEvent {}

class ScheduleEventLoad extends ScheduleEvent {
  ScheduleEventLoad({
    required this.businessId,
    this.page = 1,
    this.perPage = 20,
  });

  final int businessId;
  final int page;
  final int perPage;
}

class ScheduleEventSave extends ScheduleEvent {
  final Schedule schedule;

  ScheduleEventSave(this.schedule);
}

class ScheduleEventDelete extends ScheduleEvent {
  ScheduleEventDelete({required this.businessId, required this.id});

  final int businessId;
  final int id;
}
