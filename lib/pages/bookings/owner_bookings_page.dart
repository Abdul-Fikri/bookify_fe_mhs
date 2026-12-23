import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../bloc/booking/booking_bloc.dart';
import '../../models/booking.dart';
import '../../routes/router.dart';
import '../../services/api_client.dart';
import '_booking_helper.dart';

class _BusinessOption {
  final int id;
  final String name;

  const _BusinessOption({required this.id, required this.name});

  factory _BusinessOption.fromJson(Map<String, dynamic> json) =>
      _BusinessOption(
        id: (json['id'] as num).toInt(),
        name: (json['name'] ?? '-').toString(),
      );
}

class OwnerBookingsPage extends StatefulWidget {
  const OwnerBookingsPage({super.key});

  @override
  State<OwnerBookingsPage> createState() => _OwnerBookingsPageState();
}

class _OwnerBookingsPageState extends State<OwnerBookingsPage> {
  final _api = ApiClient();

  List<_BusinessOption> _businesses = [];
  int? _selectedBusinessId;
  bool _loadingBusinesses = true;
  String? _businessError;

  List<Booking> _bookings = const [];
  int? _loadedBusinessId;

  // 1. Ambil daftar bisnis saat halaman dibuka
  @override
  void initState() {
    super.initState();
    _loadBusinesses();
  }

  Future<void> _loadBusinesses() async {
    setState(() {
      _loadingBusinesses = true;
      _businessError = null;
    });
    try {
      final res = await _api.dio.get('/businesses');
      final body = res.data;
      final raw = body is List ? body : (body is Map ? body['data'] : null);
      final list = raw is List ? raw : const [];
      final options = list
          .whereType<Map>()
          .map((e) => _BusinessOption.fromJson(Map<String, dynamic>.from(e)))
          .toList();

      if (!mounted) return;
      setState(() {
        _businesses = options;
        _loadingBusinesses = false;
      });
      if (options.isNotEmpty) _pilihBisnis(options.first.id);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loadingBusinesses = false;
        _businessError = 'Gagal memuat daftar bisnis: $e';
      });
    }
  }

  void _pilihBisnis(int? businessId) {
    if (businessId == null) return;
    setState(() {
      _selectedBusinessId = businessId;
      _bookings = const [];
      _loadedBusinessId = null;
    });
    _reloadBookings();
  }

  void _reloadBookings() {
    final id = _selectedBusinessId;
    if (id == null) return;
    context.read<BookingBloc>().add(BookingEventLoadBusinessList(id));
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
    if (ya) bloc.add(event);
  }

  // 3. Tombol aksi sesuai status booking
  List<Widget> _buildActionButtons(int businessId, Booking item) {
    final bookingId = item.id;
    if (bookingId == null) return const [];
    final status = item.status?.toLowerCase();

    return [
      if (status == 'pending') ...[
        IconButton(
          tooltip: 'Konfirmasi',
          icon: const Icon(Icons.check),
          onPressed: () => _jalankanAksi(
            judul: 'Konfirmasi booking ini?',
            tombolYa: 'Ya, konfirmasi',
            event: BookingEventConfirm(
              businessId: businessId,
              bookingId: bookingId,
            ),
          ),
        ),
        IconButton(
          tooltip: 'Tolak',
          icon: const Icon(Icons.close),
          onPressed: () => _jalankanAksi(
            judul: 'Tolak booking ini?',
            tombolYa: 'Ya, tolak',
            event: BookingEventReject(
              businessId: businessId,
              bookingId: bookingId,
            ),
          ),
        ),
      ],
      if (status == 'confirmed') ...[
        IconButton(
          tooltip: 'Selesai',
          icon: const Icon(Icons.done_all),
          onPressed: () => _jalankanAksi(
            judul: 'Tandai booking selesai?',
            tombolYa: 'Ya, selesai',
            event: BookingEventComplete(
              businessId: businessId,
              bookingId: bookingId,
            ),
          ),
        ),
        IconButton(
          tooltip: 'Tidak Hadir',
          icon: const Icon(Icons.person_off),
          onPressed: () => _jalankanAksi(
            judul: 'Tandai customer tidak hadir?',
            tombolYa: 'Ya, tidak hadir',
            event: BookingEventNoShow(
              businessId: businessId,
              bookingId: bookingId,
            ),
          ),
        ),
      ],
      if (item.canCancel)
        IconButton(
          tooltip: 'Batalkan',
          icon: const Icon(Icons.cancel_outlined),
          onPressed: () => _jalankanAksi(
            judul: 'Batalkan booking ini?',
            tombolYa: 'Ya, batalkan',
            event: BookingEventOwnerCancel(
              businessId: businessId,
              bookingId: bookingId,
            ),
          ),
        ),
    ];
  }

  // 4. Tampilan dropdown bisnis
  Widget _buildBusinessDropdown() {
    if (_loadingBusinesses) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: LinearProgressIndicator(),
      );
    }
    if (_businessError != null) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(child: Text(_businessError!)),
            TextButton(
              onPressed: _loadBusinesses,
              child: const Text('Coba lagi'),
            ),
          ],
        ),
      );
    }
    if (_businesses.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Text('Belum ada bisnis tersedia.'),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: DropdownButtonFormField<int>(
        initialValue: _selectedBusinessId,
        isExpanded: true,
        decoration: const InputDecoration(
          labelText: 'Pilih Bisnis',
          border: OutlineInputBorder(),
        ),
        items: _businesses
            .map((b) => DropdownMenuItem(value: b.id, child: Text(b.name)))
            .toList(),
        onChanged: _pilihBisnis,
      ),
    );
  }

  // 5. Tampilan 1 kartu booking
  Widget _buildCard(int businessId, Booking item) {
    final serviceName = item.serviceName?.trim() ?? '';
    final jadwal = formatJadwal(item);
    final customer = item.customerName?.trim() ?? '';
    final catatan = item.customerNotes?.trim() ?? '';

    final title = serviceName.isNotEmpty ? serviceName : jadwal;
    final subtitle = [
      if (serviceName.isNotEmpty) jadwal,
      if (customer.isNotEmpty) customer,
      if (catatan.isNotEmpty) catatan,
    ].join(' • ');
    final buttons = _buildActionButtons(businessId, item);

    return Card(
      child: ListTile(
        title: Text(title),
        subtitle: subtitle.isEmpty ? null : Text(subtitle),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            ChipStatus(status: item.status),
            if (buttons.isNotEmpty) ...[
              const SizedBox(width: 4),
              ...buttons,
            ],
            SizedBox(width: 10,),
            IconButton(onPressed: 
            () => context.pushNamed(
                  Routes.ownerBookingDetail,
                  pathParameters: {
                    'businessId': '$businessId',
                    'bookingId': '${item.id}',
                  },
                  extra: item,
                ),
             icon: Icon(Icons.visibility_outlined))
          ],
        ),
      ),
    );
  }

  // 6. Tampilan halaman
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kelola Booking Owner')),
      body: Column(
        children: [
          _buildBusinessDropdown(),
          Expanded(
            child: BlocConsumer<BookingBloc, BookingState>(
              listenWhen: (_, s) =>
                  s is BookingStateLoadedBusinessList ||
                  s is BookingStateSaved ||
                  s is BookingStateError,
              listener: (context, state) {
                if (state is BookingStateLoadedBusinessList &&
                    state.businessId == _selectedBusinessId) {
                  _bookings = state.list;
                  _loadedBusinessId = state.businessId;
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
                  s is BookingStateLoadedBusinessList ||
                  s is BookingStateError,
              builder: (context, state) {
                final businessId = _selectedBusinessId;
                if (businessId == null) return const SizedBox.shrink();

                final hasData = _loadedBusinessId == businessId ||
                    (state is BookingStateLoadedBusinessList &&
                        state.businessId == businessId);
                final list = (state is BookingStateLoadedBusinessList &&
                        state.businessId == businessId)
                    ? state.list
                    : _bookings;

                if (state is BookingStateError && !hasData) {
                  return Center(
                    child: TextButton(
                      onPressed: _reloadBookings,
                      child: const Text(
                        'Akses ditolak. Bisnis ini bukan milik Anda.',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }

                if (!hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (list.isEmpty) {
                  return const Center(
                    child: Text('Belum ada booking untuk bisnis ini'),
                  );
                }

                return Stack(
                  children: [
                    RefreshIndicator(
                      onRefresh: () async => _reloadBookings(),
                      child: ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: list.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (_, i) => _buildCard(businessId, list[i]),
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
          ),
        ],
      ),
    );
  }
}
