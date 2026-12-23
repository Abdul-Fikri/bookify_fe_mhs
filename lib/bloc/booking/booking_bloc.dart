import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../models/booking.dart';
import '../../services/api_client.dart';

part 'booking_event.dart';
part 'booking_state.dart';

class BookingBloc extends Bloc<BookingEvent, BookingState> {
  final ApiClient _api;
  final Map<int, String> _serviceNamesCache = {};

  BookingBloc({ApiClient? api})
      : _api = api ?? ApiClient(),
        super(BookingStateInitial()) {
    // ─── Booking Customer ───────────────────────────────────────────────
    on<BookingEventLoadList>(_onLoadList);
    on<BookingEventLoadDetail>(_onLoadDetail);
    on<BookingEventSave>(_onSave);
    on<BookingEventCancel>(_onCancel);
    on<BookingEventUpdate>(_onUpdate);

    // ─── Booking Owner ──────────────────────────────────────────────────
    on<BookingEventLoadBusinessList>(_onLoadBusinessList);
    on<BookingEventLoadBusinessDetail>(_onLoadBusinessDetail);
    on<BookingEventConfirm>(
      (e, emit) => _aksiOwner(emit, e.businessId, e.bookingId, 'confirm', 'Booking dikonfirmasi'),
    );
    on<BookingEventReject>(
      (e, emit) => _aksiOwner(emit, e.businessId, e.bookingId, 'reject', 'Booking ditolak'),
    );
    on<BookingEventComplete>(
      (e, emit) => _aksiOwner(emit, e.businessId, e.bookingId, 'complete', 'Booking ditandai selesai'),
    );
    on<BookingEventNoShow>(
      (e, emit) => _aksiOwner(emit, e.businessId, e.bookingId, 'no-show', 'Booking ditandai tidak hadir'),
    );
    on<BookingEventOwnerCancel>(
      (e, emit) => _aksiOwner(emit, e.businessId, e.bookingId, 'cancel', 'Booking dibatalkan'),
    );
  }

  // ─── Handler Customer ─────────────────────────────────────────────────

  Future<void> _onLoadList(
    BookingEventLoadList event,
    Emitter<BookingState> emit,
  ) async {
    try {
      emit(BookingStateLoading());
      final res = await _api.dio.get('/my/bookings');
      final bookings = _extractList(res.data)
          .map((e) => Booking.fromJson(e as Map<String, dynamic>))
          .toList();
      await _attachServiceNames(bookings);
      emit(BookingStateLoadedList(bookings));
    } catch (e) {
      emit(BookingStateError(errorMessage(e)));
    }
  }

  Future<void> _onLoadDetail(
    BookingEventLoadDetail event,
    Emitter<BookingState> emit,
  ) async {
    try {
      emit(BookingStateLoading());
      final res = await _api.dio.get('/my/bookings/${event.id}');
      final booking = Booking.fromJson(_extractMap(res.data));
      await _attachServiceNames([booking]);
      emit(BookingStateLoadedDetail(booking));
    } catch (e) {
      emit(BookingStateError(errorMessage(e)));
    }
  }

  Future<void> _onSave(
    BookingEventSave event,
    Emitter<BookingState> emit,
  ) async {
    try {
      emit(BookingStateLoading());
      await _api.dio.post('/bookings', data: event.booking.toJson());
      emit(BookingStateSaved('Booking berhasil dibuat'));
      add(BookingEventLoadList());
    } catch (e) {
      emit(BookingStateError(errorMessage(e)));
    }
  }

  Future<void> _onCancel(
    BookingEventCancel event,
    Emitter<BookingState> emit,
  ) async {
    try {
      emit(BookingStateLoading());
      await _api.dio.post('/my/bookings/${event.id}/cancel');
      emit(BookingStateSaved('Booking dibatalkan'));
      add(BookingEventLoadList());
    } catch (e) {
      emit(BookingStateError(errorMessage(e)));
    }
  }

  Future<void> _onUpdate(
    BookingEventUpdate event,
    Emitter<BookingState> emit,
  ) async {
    try {
      emit(BookingStateLoading());
      await _api.dio.put(
        '/my/bookings/${event.booking.id}',
        data: event.booking.toJson(),
      );
      emit(BookingStateSaved('Booking diperbarui'));
      add(BookingEventLoadList());
    } catch (e) {
      emit(BookingStateError(errorMessage(e)));
    }
  }

  // ─── Handler Owner ────────────────────────────────────────────────────

  Future<void> _onLoadBusinessList(
    BookingEventLoadBusinessList event,
    Emitter<BookingState> emit,
  ) async {
    try {
      emit(BookingStateLoading());
      final res = await _api.dio.get(
        '/businesses/${event.businessId}/bookings',
      );
      final bookings = _extractList(res.data)
          .map((e) => Booking.fromJson(e as Map<String, dynamic>))
          .toList();
      await _attachServiceNames(bookings);
      emit(
        BookingStateLoadedBusinessList(
          businessId: event.businessId,
          list: bookings,
        ),
      );
    } catch (e) {
      emit(BookingStateError(errorMessage(e)));
    }
  }

  Future<void> _onLoadBusinessDetail(
    BookingEventLoadBusinessDetail event,
    Emitter<BookingState> emit,
  ) async {
    try {
      emit(BookingStateLoading());
      final res = await _api.dio.get(
        '/businesses/${event.businessId}/bookings/${event.bookingId}',
      );
      final booking = Booking.fromJson(_extractMap(res.data));
      await _attachServiceNames([booking]);
      emit(
        BookingStateLoadedBusinessDetail(
          businessId: event.businessId,
          booking: booking,
        ),
      );
    } catch (e) {
      emit(BookingStateError(errorMessage(e)));
    }
  }

  // Dipakai bersama oleh confirm, reject, complete, no-show, dan cancel.
  Future<void> _aksiOwner(
    Emitter<BookingState> emit,
    int businessId,
    int bookingId,
    String aksi,
    String pesanSukses,
  ) async {
    try {
      emit(BookingStateLoading());
      await _api.dio.post('/businesses/$businessId/bookings/$bookingId/$aksi');
      emit(BookingStateSaved(pesanSukses));
      add(BookingEventLoadBusinessList(businessId));
    } catch (e) {
      emit(BookingStateError(errorMessage(e)));
    }
  }

  // ─── Helper Parsing & Nama Layanan ────────────────────────────────────

  List<dynamic> _extractList(dynamic body) {
    if (body is List) return body;
    if (body is Map && body['data'] is List) return body['data'] as List;
    return const [];
  }

  Map<String, dynamic> _extractMap(dynamic body) {
    if (body is Map && body['data'] is Map) {
      return Map<String, dynamic>.from(body['data'] as Map);
    }
    return Map<String, dynamic>.from(body as Map);
  }

  Future<void> _attachServiceNames(List<Booking> bookings) async {
    final needLookup = bookings.any(
      (b) =>
          (b.serviceName == null || b.serviceName!.trim().isEmpty) &&
          b.serviceId != null &&
          !_serviceNamesCache.containsKey(b.serviceId),
    );

    if (needLookup) {
      try {
        final bizRes = await _api.dio.get('/businesses');
        final businessIds = _extractList(bizRes.data)
            .whereType<Map>()
            .map((e) => num.tryParse('${e['id']}')?.toInt())
            .whereType<int>();
        final serviceResponses = await Future.wait(
          businessIds.map((id) => _api.dio.get('/businesses/$id/services')),
        );
        for (final res in serviceResponses) {
          for (final item in _extractList(res.data).whereType<Map>()) {
            final id = num.tryParse('${item['id']}')?.toInt();
            final name = item['name']?.toString();
            if (id != null && name != null && name.trim().isNotEmpty) {
              _serviceNamesCache[id] = name;
            }
          }
        }
      } catch (_) {
        // Kalau gagal ambil nama layanan, daftar booking tetap tampil.
      }
    }

    for (final b in bookings) {
      if ((b.serviceName == null || b.serviceName!.trim().isEmpty) &&
          b.serviceId != null) {
        b.serviceName = _serviceNamesCache[b.serviceId];
      }
    }
  }

  String errorMessage(Object e) {
    if (e is DioException) {
      return _api.extractErrorMessage(e);
    }
    return e.toString();
  }
}
