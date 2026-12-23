import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../services/api_client.dart';
import '../../../services/availability_service.dart';

part 'availability_event.dart';
part 'availability_state.dart';

class AvailabilityBloc extends Bloc<AvailabilityEvent, AvailabilityState> {
  AvailabilityBloc({AvailabilityService? service})
    : _service = service ?? AvailabilityService(),
      super(AvailabilityStateInitial()) {
    on<AvailabilityEventLoad>(_onLoad);
  }

  final AvailabilityService _service;

  Future<void> _onLoad(
    AvailabilityEventLoad event,
    Emitter<AvailabilityState> emit,
  ) async {
    emit(AvailabilityStateLoading());
    try {
      final slots = await _service.getAvailability(
        businessId: event.businessId,
        serviceId: event.serviceId,
        date: event.date,
      );
      emit(AvailabilityStateLoaded(slots));
    } on ApiException catch (e) {
      emit(AvailabilityStateError(e.message));
    } catch (e) {
      emit(AvailabilityStateError(e.toString()));
    }
  }
}
