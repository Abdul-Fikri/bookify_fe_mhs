import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../models/booking.dart';
import '../../services/api_client.dart';

part 'booking_event.dart';
part 'booking_state.dart';

class BookingBloc extends Bloc<BookingEvent, BookingState> {
  final ApiClient _api;

  BookingBloc({ApiClient? api})
    : _api = api ?? ApiClient(),
      super(BookingStateInitial()) {
    on<BookingEventLoadList>((event, emit) async {
      try {
        emit(BookingStateLoading());
        final res = await _api.dio.get('/my/bookings');
        final body = res.data;
        final list = body is List
            ? body
            : (body is Map && body['data'] is List
                  ? body['data'] as List
                  : <dynamic>[]);
        emit(
          BookingStateLoadedList(
            list
                .map((e) => Booking.fromJson(e as Map<String, dynamic>))
                .toList(),
          ),
        );
      } catch (e) {
        emit(BookingStateError(errorMessage(e)));
      }
    });

    on<BookingEventSave>((event, emit) async {
      try {
        emit(BookingStateLoading());
        await _api.dio.post('/bookings', data: event.booking.toJson());
        emit(BookingStateSaved('Booking berhasil dibuat'));
        add(BookingEventLoadList());
      } catch (e) {
        emit(BookingStateError(errorMessage(e)));
      }
    });

    on<BookingEventCancel>((event, emit) async {
      try {
        emit(BookingStateLoading());
        await _api.dio.post('/my/bookings/${event.id}/cancel');
        emit(BookingStateSaved('Booking dibatalkan'));
        add(BookingEventLoadList());
      } catch (e) {
        emit(BookingStateError(errorMessage(e)));
      }
    });

    on<BookingEventUpdate>((event, emit) async {
      try {
        emit(BookingStateLoading());
        await _api.dio.put(
          '/my/bookings/${event.booking.id}',
          data: event.booking.toJson(),
        ); // ganti sesuai endpoint backend
        emit(BookingStateSaved('Booking diperbarui'));
        add(BookingEventLoadList());
      } catch (e) {
        emit(BookingStateError(errorMessage(e)));
      }
    });
  }

  String errorMessage(Object e) {
    if (e is DioException) {
      return _api.extractErrorMessage(e);
    }
    return e.toString();
  }
}
