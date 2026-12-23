import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../bloc/notification/notification_bloc.dart';
// Pakai alias "model" supaya tidak bentrok dengan Notification bawaan Flutter
import '../../models/notification.dart' as model;

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  // false = tab "Semua", true = tab "Belum dibaca"
  bool _onlyUnread = false;
  List<model.Notification> _notifications = const [];
  bool _hasLoadedOnce = false;

  // 1. Ambil daftar notifikasi saat halaman dibuka
  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  void _loadNotifications() {
    final bloc = context.read<NotificationBloc>();
    if (_onlyUnread) {
      bloc.add(NotificationEventLoadUnread());
    } else {
      bloc.add(NotificationEventLoadAll());
    }
  }

  // 2. Ganti filter "Semua" / "Belum dibaca"
  void _gantiFilter(bool onlyUnread) {
    if (_onlyUnread == onlyUnread) return;
    setState(() {
      _onlyUnread = onlyUnread;
      _hasLoadedOnce = false;
      _notifications = const [];
    });
    _loadNotifications();
  }

  // 3. Tandai 1 notifikasi sudah dibaca
  void _tandaiDibaca(model.Notification item) {
    if (item.id == null || item.isRead) return;
    context.read<NotificationBloc>().add(
          NotificationEventMarkRead(id: item.id!, onlyUnread: _onlyUnread),
        );
  }

  // 4. Tandai semua notifikasi sudah dibaca
  void _tandaiSemuaDibaca() {
    context.read<NotificationBloc>().add(
          NotificationEventMarkAllRead(onlyUnread: _onlyUnread),
        );
  }

  String _formatWaktu(DateTime? dt) {
    if (dt == null) return '';
    return DateFormat('d MMM yyyy, HH:mm').format(dt.toLocal());
  }

  // 5. Tombol filter Semua / Belum dibaca
  Widget _buildFilterBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Row(
        children: [
          ChoiceChip(
            label: const Text('Semua'),
            selected: !_onlyUnread,
            onSelected: (_) => _gantiFilter(false),
          ),
          const SizedBox(width: 8),
          ChoiceChip(
            label: const Text('Belum dibaca'),
            selected: _onlyUnread,
            onSelected: (_) => _gantiFilter(true),
          ),
        ],
      ),
    );
  }

  // 6. Tampilan 1 kartu notifikasi
  Widget _buildCard(model.Notification item) {
    final title = (item.title?.trim().isNotEmpty == true)
        ? item.title!.trim()
        : (item.type?.trim().isNotEmpty == true
            ? item.type!.trim()
            : 'Notifikasi');
    final message = item.message?.trim() ?? '';
    final waktu = _formatWaktu(item.createdAt);
    final subtitle = [
      if (message.isNotEmpty) message,
      if (waktu.isNotEmpty) waktu,
    ].join('\n');

    return Card(
      child: ListTile(
        onTap: item.isRead ? null : () => _tandaiDibaca(item),
        leading: Icon(
          item.isRead
              ? Icons.mark_email_read_outlined
              : Icons.mark_email_unread_outlined,
        ),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: item.isRead ? FontWeight.normal : FontWeight.bold,
          ),
        ),
        subtitle: subtitle.isEmpty ? null : Text(subtitle),
        isThreeLine: message.isNotEmpty && waktu.isNotEmpty,
        trailing: item.isRead
            ? null
            : IconButton(
                tooltip: 'Tandai dibaca',
                icon: const Icon(Icons.done),
                onPressed: () => _tandaiDibaca(item),
              ),
      ),
    );
  }

  // 7. Tampilan halaman
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifikasi'),
        actions: [
          TextButton(
            onPressed: _tandaiSemuaDibaca,
            child: const Text('Baca semua'),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildFilterBar(),
          Expanded(
            child: BlocConsumer<NotificationBloc, NotificationState>(
              listener: (context, state) {
                if (state is NotificationStateLoaded &&
                    state.onlyUnread == _onlyUnread) {
                  _notifications = state.list;
                  _hasLoadedOnce = true;
                } else if (state is NotificationStateSaved) {
                  ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text(state.message)));
                } else if (state is NotificationStateError) {
                  ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text(state.message)));
                }
              },
              builder: (context, state) {
                final hasData =
                    _hasLoadedOnce || state is NotificationStateLoaded;
                final list = (state is NotificationStateLoaded &&
                        state.onlyUnread == _onlyUnread)
                    ? state.list
                    : _notifications;

                if (state is NotificationStateError && !hasData) {
                  return Center(
                    child: TextButton(
                      onPressed: _loadNotifications,
                      child: Text(
                        '${state.message}\nKetuk untuk coba lagi',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }

                if (!hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (list.isEmpty) {
                  return Center(
                    child: Text(
                      _onlyUnread
                          ? 'Tidak ada notifikasi belum dibaca'
                          : 'Belum ada notifikasi',
                    ),
                  );
                }

                return Stack(
                  children: [
                    RefreshIndicator(
                      onRefresh: () async => _loadNotifications(),
                      child: ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: list.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (_, i) => _buildCard(list[i]),
                      ),
                    ),
                    if (state is NotificationStateLoading)
                      const Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        child: LinearProgressIndicator(),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
