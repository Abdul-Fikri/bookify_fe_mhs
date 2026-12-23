import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../models/business_hours.dart';
import '../../../services/api_client.dart';
import '../../../services/business_hours_service.dart';

part 'business_hours_event.dart';
part 'business_hours_state.dart';

class BusinessHoursBloc extends Bloc<BusinessHoursEvent, BusinessHoursState> {
  BusinessHoursBloc({BusinessHoursService? service})
    : _service = service ?? BusinessHoursService(),
      super(BusinessHoursStateInitial()) {
    on<BusinessHoursEventLoad>(_onLoad);
    on<BusinessHoursEventSave>(_onSave);
  }

  final BusinessHoursService _service;

  Future<void> _onLoad(
    BusinessHoursEventLoad event,
    Emitter<BusinessHoursState> emit,
  ) async {
    emit(BusinessHoursStateLoading());
    await _fetch(event.businessId, emit);
  }

  Future<void> _onSave(
    BusinessHoursEventSave event,
    Emitter<BusinessHoursState> emit,
  ) async {
    try {
      await _service.updateBusinessHours(event.businessId, event.hours);
      emit(BusinessHoursStateSaved('Jam operasional berhasil disimpan'));
      await _fetch(event.businessId, emit);
    } on ApiException catch (e) {
      emit(BusinessHoursStateError(e.message));
    } catch (e) {
      emit(BusinessHoursStateError(e.toString()));
    }
  }

  Future<void> _fetch(int businessId, Emitter<BusinessHoursState> emit) async {
    try {
      final hours = await _service.getBusinessHours(businessId);
      hours.sort((a, b) => a.dayOfWeek.compareTo(b.dayOfWeek));
      emit(BusinessHoursStateLoaded(hours));
    } on ApiException catch (e) {
      emit(BusinessHoursStateError(e.message));
    } catch (e) {
      emit(BusinessHoursStateError(e.toString()));
    }
  }
}
