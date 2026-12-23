import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../bloc/booking/booking_bloc.dart';
import '../../models/booking.dart';
import '../../routes/router.dart';
import '_booking_helper.dart';

class ShowBookingPage extends StatefulWidget {
  final int bookingId;
  final Booking? initialItem;

  const ShowBookingPage({
    super.key,
    required this.bookingId,
    this.initialItem,
  });

  @override
  State<ShowBookingPage> createState() => _ShowBookingPageState();
}

class _ShowBookingPageState extends State<ShowBookingPage> {
  Booking? _booking;

  // 1. Ambil detail booking dari API saat halaman dibuka
  @override
  void initState() {
    super.initState();
    _booking = widget.initialItem;
    _loadDetail();
  }

  void _loadDetail() {
    context.read<BookingBloc>().add(BookingEventLoadDetail(widget.bookingId));
  }

  // 2. Fungsi edit & batalkan booking
  Future<void> _openEdit(Booking data) async {
    if (data.id == null) return;
    final saved = await context.pushNamed<bool>(
      Routes.bookingEdit,
      pathParameters: {'id': '${data.id}'},
      extra: data,
    );
    if (saved == true && mounted) _loadDetail();
  }

  Future<void> _batalkan(Booking data) async {
    if (!data.canCancel) return;
    final ya = await tanyaKonfirmasi(
      context,
      judul: 'Batalkan booking?',
      tombolYa: 'Ya, batalkan',
      tombolBatal: 'Tidak',
    );
    if (ya && mounted) {
      context.read<BookingBloc>().add(BookingEventCancel(data.id!));
      context.pop();
    }
  }

  // 3. Tampilan halaman
  @override
  Widget build(BuildContext context) {
    return BlocConsumer<BookingBloc, BookingState>(
      listenWhen: (_, s) =>
          s is BookingStateLoadedDetail || s is BookingStateError,
      listener: (context, state) {
        if (state is BookingStateLoadedDetail &&
            state.booking.id == widget.bookingId) {
          _booking = state.booking;
        }
        if (!(ModalRoute.of(context)?.isCurrent ?? false)) return;
        if (state is BookingStateError) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(state.message)));
        }
      },
      buildWhen: (_, s) =>
          s is BookingStateLoading ||
          s is BookingStateLoadedDetail ||
          s is BookingStateError,
      builder: (context, state) {
        final data = _booking;

        if (state is BookingStateError && data == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Detail Booking')),
            body: Center(
              child: TextButton(
                onPressed: _loadDetail,
                child: Text(
                  '${state.message}\nKetuk untuk coba lagi',
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          );
        }

        if (data == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Detail Booking')),
            body: const Center(child: CircularProgressIndicator()),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text('Detail Booking'),
            actions: [
              if (data.id != null)
                IconButton(
                  tooltip: 'Edit',
                  onPressed: () => _openEdit(data),
                  icon: const Icon(Icons.edit_outlined),
                ),
            ],
          ),
          body: Stack(
            children: [
              Column(
                children: [
                  Expanded(
                    child: RefreshIndicator(
                      onRefresh: () async => _loadDetail(),
                      child: ListView(
                        children: [
                          BarisInfo(label: 'Layanan', nilai: data.serviceName),
                          BarisInfo(
                            label: 'Tanggal',
                            nilai: formatTanggal(
                              data.bookingDate,
                              pattern: 'd MMMM yyyy',
                            ),
                          ),
                          BarisInfo(
                            label: 'Jam mulai',
                            nilai: formatJam(data.startTime),
                          ),
                          BarisInfo(label: 'Catatan', nilai: data.customerNotes),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => context.pop(),
                            child: const Text('Kembali'),
                          ),
                        ),
                        if (data.canCancel) ...[
                          const SizedBox(width: 12),
                          Expanded(
                            child: FilledButton(
                              onPressed: () => _batalkan(data),
                              child: const Text('Batalkan'),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
              if (state is BookingStateLoading)
                const Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: LinearProgressIndicator(),
                ),
            ],
          ),
        );
      },
    );
  }
}
