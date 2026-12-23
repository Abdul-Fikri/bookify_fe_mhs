import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../bloc/booking/booking_bloc.dart';
import '../../models/booking.dart';
import '../../routes/router.dart';
import '_booking_helper.dart';

class ShowOwnerBookingPage extends StatefulWidget {
  final int businessId;
  final int bookingId;
  final Booking? initialItem;

  const ShowOwnerBookingPage({
    super.key,
    required this.businessId,
    required this.bookingId,
    this.initialItem,
  });

  @override
  State<ShowOwnerBookingPage> createState() => _ShowOwnerBookingPageState();
}

class _ShowOwnerBookingPageState extends State<ShowOwnerBookingPage> {
  Booking? _booking;

  // 1. Ambil detail booking owner dari API saat halaman dibuka
  @override
  void initState() {
    super.initState();
    _booking = widget.initialItem;
    _loadDetail();
  }

  void _loadDetail() {
    context.read<BookingBloc>().add(
          BookingEventLoadBusinessDetail(
            businessId: widget.businessId,
            bookingId: widget.bookingId,
          ),
        );
  }

  // 2. Jalankan aksi owner setelah konfirmasi dialog
  Future<void> _jalankanAksi({
    required String judul,
    required String tombolYa,
    required BookingEvent event,
  }) async {
    final bloc = context.read<BookingBloc>();
    final ya = await tanyaKonfirmasi(
      context,
      judul: judul,
      tombolYa: tombolYa,
    );
    if (ya && mounted) bloc.add(event);
  }

  // 3. Tombol aksi sesuai status booking
  List<Widget> _buildActionButtons(Booking data, bool loading) {
    final status = data.status?.toLowerCase();
    final bizId = widget.businessId;
    final bookId = widget.bookingId;

    return [
      if (status == 'pending') ...[
        FilledButton.tonal(
          onPressed: loading
              ? null
              : () => _jalankanAksi(
                    judul: 'Konfirmasi booking ini?',
                    tombolYa: 'Ya, konfirmasi',
                    event: BookingEventConfirm(
                      businessId: bizId,
                      bookingId: bookId,
                    ),
                  ),
          child: const Text('Konfirmasi'),
        ),
        FilledButton.tonal(
          onPressed: loading
              ? null
              : () => _jalankanAksi(
                    judul: 'Tolak booking ini?',
                    tombolYa: 'Ya, tolak',
                    event: BookingEventReject(
                      businessId: bizId,
                      bookingId: bookId,
                    ),
                  ),
          child: const Text('Tolak'),
        ),
      ],
      if (status == 'confirmed') ...[
        FilledButton.tonal(
          onPressed: loading
              ? null
              : () => _jalankanAksi(
                    judul: 'Tandai booking selesai?',
                    tombolYa: 'Ya, selesai',
                    event: BookingEventComplete(
                      businessId: bizId,
                      bookingId: bookId,
                    ),
                  ),
          child: const Text('Selesai'),
        ),
        FilledButton.tonal(
          onPressed: loading
              ? null
              : () => _jalankanAksi(
                    judul: 'Tandai customer tidak hadir?',
                    tombolYa: 'Ya, tidak hadir',
                    event: BookingEventNoShow(
                      businessId: bizId,
                      bookingId: bookId,
                    ),
                  ),
          child: const Text('Tidak Hadir'),
        ),
      ],
      if (data.canCancel)
        FilledButton.tonal(
          onPressed: loading
              ? null
              : () => _jalankanAksi(
                    judul: 'Batalkan booking ini?',
                    tombolYa: 'Ya, batalkan',
                    event: BookingEventOwnerCancel(
                      businessId: bizId,
                      bookingId: bookId,
                    ),
                  ),
          child: const Text('Batalkan'),
        ),
    ];
  }

  // 4. Tampilan halaman
  @override
  Widget build(BuildContext context) {
    return BlocConsumer<BookingBloc, BookingState>(
      listenWhen: (_, s) =>
          s is BookingStateLoadedBusinessDetail ||
          s is BookingStateSaved ||
          s is BookingStateError,
      listener: (context, state) {
        if (state is BookingStateLoadedBusinessDetail &&
            state.businessId == widget.businessId &&
            state.booking.id == widget.bookingId) {
          _booking = state.booking;
        }
        if (!(ModalRoute.of(context)?.isCurrent ?? false)) return;
        if (state is BookingStateSaved) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(state.message)));
          _loadDetail();
        } else if (state is BookingStateError) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(state.message)));
        }
      },
      buildWhen: (_, s) =>
          s is BookingStateLoading ||
          s is BookingStateLoadedBusinessDetail ||
          s is BookingStateError,
      builder: (context, state) {
        final data = _booking;

        if (state is BookingStateError && data == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Detail Booking Owner')),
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
            appBar: AppBar(title: const Text('Detail Booking Owner')),
            body: const Center(child: CircularProgressIndicator()),
          );
        }

        final loading = state is BookingStateLoading;
        final buttons = _buildActionButtons(data, loading);

        return Scaffold(
          appBar: AppBar(title: const Text('Detail Booking Owner')),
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
                          if (data.customerName?.trim().isNotEmpty == true)
                            BarisInfo(
                              label: 'Customer',
                              nilai: data.customerName,
                            ),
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
                          BarisInfo(
                            label: 'Status',
                            nilai: data.status,
                          ),
                          BarisInfo(label: 'Catatan', nilai: data.customerNotes),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (buttons.isNotEmpty) ...[
                          Wrap(spacing: 8, runSpacing: 8, children: buttons),
                          const SizedBox(height: 12),
                        ],
                        OutlinedButton(
                          onPressed: () => context.pop(),
                          child: const Text('Kembali'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (loading)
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
