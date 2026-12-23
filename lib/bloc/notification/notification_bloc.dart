import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// Pakai alias "model" supaya tidak bentrok dengan Notification bawaan Flutter
import '../../models/notification.dart' as model;
import '../../services/api_client.dart';

part 'notification_event.dart';
part 'notification_state.dart';

class NotificationBloc extends Bloc<NotificationEvent, NotificationState> {
  final ApiClient _api;

  NotificationBloc({ApiClient? api})
      : _api = api ?? ApiClient(),
        super(NotificationStateInitial()) {
    on<NotificationEventLoadAll>(
      (event, emit) => _loadList(emit, '/notifications', onlyUnread: false),
    );
    on<NotificationEventLoadUnread>(
      (event, emit) => _loadList(emit, '/notifications/unread', onlyUnread: true),
    );
    on<NotificationEventMarkRead>(_onMarkRead);
    on<NotificationEventMarkAllRead>(_onMarkAllRead);
  }

  // 1 & 2. Ambil daftar notifikasi (semua atau belum dibaca)
  Future<void> _loadList(
    Emitter<NotificationState> emit,
    String path, {
    required bool onlyUnread,
  }) async {
    try {
      emit(NotificationStateLoading());
      final res = await _api.dio.get(path);
      final list = _extractList(res.data)
          .whereType<Map>()
          .map((e) => model.Notification.fromJson(Map<String, dynamic>.from(e)))
          .toList();
      emit(NotificationStateLoaded(list: list, onlyUnread: onlyUnread));
    } catch (e) {
      emit(NotificationStateError(_errorMessage(e)));
    }
  }

  // 3. Tandai 1 notifikasi sudah dibaca lalu muat ulang daftar
  Future<void> _onMarkRead(
    NotificationEventMarkRead event,
    Emitter<NotificationState> emit,
  ) async {
    try {
      emit(NotificationStateLoading());
      await _api.dio.post('/notifications/${event.id}/read');
      emit(NotificationStateSaved('Notifikasi ditandai sudah dibaca'));
      _reload(event.onlyUnread);
    } catch (e) {
      emit(NotificationStateError(_errorMessage(e)));
    }
  }

  // 4. Tandai semua notifikasi sudah dibaca lalu muat ulang daftar
  Future<void> _onMarkAllRead(
    NotificationEventMarkAllRead event,
    Emitter<NotificationState> emit,
  ) async {
    try {
      emit(NotificationStateLoading());
      await _api.dio.post('/notifications/read-all');
      emit(NotificationStateSaved('Semua notifikasi ditandai sudah dibaca'));
      _reload(event.onlyUnread);
    } catch (e) {
      emit(NotificationStateError(_errorMessage(e)));
    }
  }

  // Helper: refresh tab yang sedang aktif
  void _reload(bool onlyUnread) {
    if (onlyUnread) {
      add(NotificationEventLoadUnread());
    } else {
      add(NotificationEventLoadAll());
    }
  }

  // Helper: dukung response List langsung atau { "data": [...] }
  List<dynamic> _extractList(dynamic body) {
    if (body is List) return body;
    if (body is Map && body['data'] is List) return body['data'] as List;
    return const [];
  }

  String _errorMessage(Object e) {
    if (e is DioException) return _api.extractErrorMessage(e);
    return e.toString();
  }
}
