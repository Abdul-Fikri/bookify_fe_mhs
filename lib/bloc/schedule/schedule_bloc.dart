import 'package:flutter_bloc/flutter_bloc.dart';

import '../../models/paginated_response.dart';
import '../../models/schedule.dart';
import '../../services/api_client.dart';
import '../../services/schedule_service.dart';

part 'schedule_event.dart';
part 'schedule_state.dart';

class ScheduleBloc extends Bloc<ScheduleEvent, ScheduleState> {
  ScheduleBloc({ScheduleService? service})
    : _service = service ?? ScheduleService(),
      super(ScheduleStateInitial()) {
    on<ScheduleEventLoad>(_onLoad);
    on<ScheduleEventSave>(_onSave);
    on<ScheduleEventDelete>(_onDelete);
  }

  final ScheduleService _service;

  Future<void> _onLoad(
    ScheduleEventLoad event,
    Emitter<ScheduleState> emit,
  ) async {
    emit(ScheduleStateLoading());
    await _fetch(
      event.businessId,
      emit,
      page: event.page,
      perPage: event.perPage,
    );
  }

  Future<void> _onSave(
    ScheduleEventSave event,
    Emitter<ScheduleState> emit,
  ) async {
    try {
      await _service.postDayOff(event.schedule.businessId, event.schedule);
      emit(ScheduleStateSaved('Hari libur berhasil ditambahkan'));
      await _fetch(event.schedule.businessId, emit); // muat ulang daftar
    } on ApiException catch (e) {
      emit(ScheduleStateError(e.message));
    } catch (e) {
      emit(ScheduleStateError(e.toString()));
    }
  }

  Future<void> _onDelete(
    ScheduleEventDelete event,
    Emitter<ScheduleState> emit,
  ) async {
    try {
      await _service.deleteDayOff(event.businessId, event.id);
      emit(ScheduleStateDeleted('Hari libur berhasil dihapus'));
      await _fetch(event.businessId, emit); // muat ulang daftar
    } on ApiException catch (e) {
      emit(ScheduleStateError(e.message));
    } catch (e) {
      emit(ScheduleStateError(e.toString()));
    }
  }

  // Dipakai bersama oleh Load, Save, dan Delete
  Future<void> _fetch(
    int businessId,
    Emitter<ScheduleState> emit, {
    int page = 1,
    int perPage = 20,
  }) async {
    try {
      final result = await _service.getDayOff(
        businessId: businessId,
        page: page,
        perPage: perPage,
      );
      emit(ScheduleStateLoaded(result));
    } on ApiException catch (e) {
      emit(ScheduleStateError(e.message));
    } catch (e) {
      emit(ScheduleStateError(e.toString()));
    }
  }
}
