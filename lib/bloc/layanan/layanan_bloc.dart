import 'package:bloc/bloc.dart';

import '../../models/layanan.dart';
import '../../models/paginated_response.dart';
import '../../services/api_client.dart';
import '../../services/layanan_service.dart';

part 'layanan_event.dart';
part 'layanan_state.dart';

class LayananBloc extends Bloc<LayananEvent, LayananState> {
  LayananBloc({LayananService? service})
      : _service = service ?? LayananService(),
        super(LayananStateInitial()) {
    on<LayananEventLoad>((event, emit) async {
      try {
        emit(LayananStateLoading());

        final result = await _service.getAllLayananPaginated(
          page: event.page,
          perPage: event.perPage,
          q: event.q,
        );

        emit(LayananStateLoaded(result));
      } on ApiException catch (e) {
        emit(LayananStateError(e.message));
      } catch (e) {
        emit(LayananStateError(e.toString()));
      }
    });

    on<LayananEventSave>((event, emit) async {
      try {
        emit(LayananStateLoading());

        await _service.postLayanan(
          event.businessId,
          event.layanan,
        );

        emit(LayananStateSaved('Data berhasil ditambahkan'));
      } on ApiException catch (e) {
        emit(LayananStateError(e.message));
      } catch (e) {
        emit(LayananStateError(e.toString()));
      }
    });

    on<LayananEventUpdate>((event, emit) async {
      try {
        emit(LayananStateLoading());

        final result = await _service.updateLayanan(
          event.businessId,
          event.layanan,
        );

        emit(LayananStateUpdated(result));
      } on ApiException catch (e) {
        emit(LayananStateError(e.message));
      } catch (e) {
        emit(LayananStateError(e.toString()));
      }
    });

    on<LayananEventDelete>((event, emit) async {
      try {
        emit(LayananStateLoading());

        await _service.deleteLayanan(
          event.businessId,
          event.id,
        );

        emit(LayananStateDeleted('Data berhasil dihapus'));
      } on ApiException catch (e) {
        emit(LayananStateError(e.message));
      } catch (e) {
        emit(LayananStateError(e.toString()));
      }
    });
  }

  final LayananService _service;
}
