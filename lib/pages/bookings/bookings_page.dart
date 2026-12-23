import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../bloc/booking/booking_bloc.dart';
import '../../models/booking.dart';
import '../../routes/router.dart';
import '_booking_helper.dart';

class BookingsPage extends StatefulWidget {
  const BookingsPage({super.key});

  @override
  State<BookingsPage> createState() => _BookingsPageState();
}

class _BookingsPageState extends State<BookingsPage> {
  List<Booking> _bookings = const [];
  bool _hasLoadedOnce = false;

  // 1. Ambil daftar booking saat halaman dibuka
  @override
  void initState() {
    super.initState();
    _loadList();
  }

  void _loadList() {
    context.read<BookingBloc>().add(BookingEventLoadList());
  }

  // 2. Fungsi batalkan booking
  Future<void> _batalkan(Booking item) async {
    if (!item.canCancel) return;
    final bloc = context.read<BookingBloc>();
    final ya = await tanyaKonfirmasi(
      context,
      judul: 'Batalkan booking?',
      tombolYa: 'Ya, batalkan',
      tombolBatal: 'Tidak',
    );
    if (ya) bloc.add(BookingEventCancel(item.id!));
  }

  // 3. Tampilan 1 kartu booking
  Widget _buildCard(Booking item) {
    final serviceName = item.serviceName?.trim() ?? '';
    final jadwal = formatJadwal(item);
    final catatan = item.customerNotes?.trim() ?? '';

    final title = serviceName.isNotEmpty ? serviceName : jadwal;
    final subtitle = [
      if (serviceName.isNotEmpty) jadwal,
      if (catatan.isNotEmpty) catatan,
    ].join(' • ');

    return Card(
      child: ListTile(
        title: Text(title),
        subtitle: subtitle.isEmpty ? null : Text(subtitle),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (item.id != null) ...[
              IconButton(
                tooltip: 'Detail',
                icon: const Icon(Icons.visibility_outlined, size: 20),
                onPressed: () => context.pushNamed(
                  Routes.bookingDetail,
                  pathParameters: {'id': '${item.id}'},
                  extra: item,
                ),
              ),
              IconButton(
                tooltip: 'Edit',
                icon: const Icon(Icons.edit_outlined, size: 20),
                onPressed: () => context.pushNamed(
                  Routes.bookingEdit,
                  pathParameters: {'id': '${item.id}'},
                  extra: item,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // 4. Tampilan halaman
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Booking Saya'),
        actions: [
          IconButton(
            tooltip: 'Notifikasi',
            onPressed: () => context.pushNamed(Routes.notifications),
            icon: const Icon(Icons.notifications_outlined),
          ),
          IconButton(
            tooltip: 'Kelola Booking Owner',
            onPressed: () => context.pushNamed(Routes.ownerBookings),
            icon: const Icon(Icons.store_outlined),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.pushNamed(Routes.bookingAdd),
        icon: const Icon(Icons.add),
        label: const Text('Booking baru'),
      ),
      body: BlocConsumer<BookingBloc, BookingState>(
        listenWhen: (_, s) =>
            s is BookingStateLoadedList ||
            s is BookingStateSaved ||
            s is BookingStateError,
        listener: (context, state) {
          if (state is BookingStateLoadedList) {
            _bookings = state.list;
            _hasLoadedOnce = true;
          }
          if (!(ModalRoute.of(context)?.isCurrent ?? false)) return;
          if (state is BookingStateSaved) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(state.message)));
          } else if (state is BookingStateError) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(state.message)));
          }
        },
        buildWhen: (_, s) =>
            s is BookingStateLoading ||
            s is BookingStateLoadedList ||
            s is BookingStateError,
        builder: (context, state) {
          final hasData = _hasLoadedOnce || state is BookingStateLoadedList;
          final list =
              state is BookingStateLoadedList ? state.list : _bookings;

          if (state is BookingStateError && !hasData) {
            return Center(
              child: TextButton(
                onPressed: _loadList,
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
            return const Center(child: Text('Belum ada booking'));
          }

          return Stack(
            children: [
              RefreshIndicator(
                onRefresh: () async => _loadList(),
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: list.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (_, i) => _buildCard(list[i]),
                ),
              ),
              if (state is BookingStateLoading)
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
    );
  }
}
