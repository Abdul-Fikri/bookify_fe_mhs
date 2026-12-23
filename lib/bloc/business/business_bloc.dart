import 'package:bloc/bloc.dart';

import '../../models/business.dart';
import '../../models/paginated_response.dart';
import '../../services/api_client.dart';
import '../../services/business_service.dart';

part 'business_event.dart';
part 'business_state.dart';

class BusinessBloc extends Bloc<BusinessEvent, BusinessState> {
  BusinessBloc({BusinessService? service})
    : _service = service ?? BusinessService(),
      super(BusinessStateInitial()) {
    on<BusinessEventLoad>((event, emit) async {
      try {
        emit(BusinessStateLoading());
        final result = await _service.getBusinesses(
          page: event.page,
          perPage: event.perPage,
          q: event.q,
          city: event.city,
        );
        emit(BusinessStateLoaded(result));
      } on ApiException catch (e) {
        emit(BusinessStateError(e.message));
      } catch (e) {
        emit(BusinessStateError(e.toString()));
      }
    });

    on<BusinessEventLoadDetail>(((event, emit) async {
      try {
        emit(BusinessStateLoading());
        final result = await _service.getBusinessDetail(event.id);
        emit(BusinessStateLoadDetail(result));
      } on ApiException catch (e) {
        emit(BusinessStateError(e.message));
      } catch (e) {
        emit(BusinessStateError(e.toString()));
      }
    }));

    on<BusinessEventSave>(((event, emit) async {
      try {
        emit(BusinessStateLoading());
        await _service.postBusiness(event.business);
        emit(BusinessStateSaved('Data saved'));
      } on ApiException catch (e) {
        emit(BusinessStateError(e.message));
      } catch (e) {
        emit(BusinessStateError(e.toString()));
      }
    }));

    on<BusinessEventUpdate>(((event, emit) async {
      try {
        emit(BusinessStateLoading());
        final result = await _service.updateBusiness(
          business: event.business,
          id: event.business.id.toString(),
        );
        emit(BusinessStateUpdated(result));
      } on ApiException catch (e) {
        emit(BusinessStateError(e.message));
      } catch (e) {
        emit(BusinessStateError(e.toString()));
      }
    }));

    on<BusinessEventDelete>(((event, emit) async {
      try {
        emit(BusinessStateLoading());
        final result = await _service.deleteBusiness(
          id: event.id.toString(),
        );
        emit(BusinessStateDeleted(result));
      } on ApiException catch (e) {
        emit(BusinessStateError(e.message));
      } catch (e) {
        emit(BusinessStateError(e.toString()));
      }
    }));
  }

  final BusinessService _service;
}
