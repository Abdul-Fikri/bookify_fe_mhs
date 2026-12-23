import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../bloc/booking/booking_bloc.dart';
import '../../models/booking.dart';
import '../../routes/router.dart';
import '../../services/api_client.dart';

class _DropdownOption {
  final int id;
  final String name;

  const _DropdownOption({required this.id, required this.name});

  factory _DropdownOption.fromJson(Map<String, dynamic> json) {
    return _DropdownOption(
      id: (json['id'] as num).toInt(),
      name: (json['name'] ?? '-').toString(),
    );
  }
}

class FormBooking extends StatefulWidget {
  final String title;
  final Booking? item; // null = tambah, ada isi = edit

  const FormBooking({super.key, required this.title, this.item});

  @override
  State<FormBooking> createState() => _FormBookingState();
}

class _FormBookingState extends State<FormBooking> {
  final _formKey = GlobalKey<FormState>();
  final _api = ApiClient();

  final _tanggalCtrl = TextEditingController();
  final _jamCtrl = TextEditingController();
  late final _catatanCtrl = TextEditingController(
    text: widget.item?.customerNotes ?? '',
  );

  // Dipakai hanya saat tambah booking (item == null)
  List<_DropdownOption> _services = [];
  int? _serviceId;
  bool _loadingServices = false;

  DateTime? _tanggal;
  TimeOfDay? _jam;

  bool get _isTambah => widget.item == null;

  @override
  void initState() {
    super.initState();
    _isiDataAwal();
    if (_isTambah) _loadServices();
  }

  void _isiDataAwal() {
    _serviceId = widget.item?.serviceId;
    _tanggal = widget.item?.bookingDate;
    final startTime = widget.item?.startTime?.toLocal();

    if (_tanggal != null) {
      _tanggalCtrl.text = DateFormat('d MMM yyyy').format(_tanggal!);
    }
    if (startTime != null) {
      _jam = TimeOfDay.fromDateTime(startTime);
      _jamCtrl.text = DateFormat('HH:mm').format(startTime);
    }
  }

  @override
  void dispose() {
    _tanggalCtrl.dispose();
    _jamCtrl.dispose();
    _catatanCtrl.dispose();
    super.dispose();
  }

  Future<List<_DropdownOption>> _fetchOptions(String path) async {
    final res = await _api.dio.get(path);
    final body = res.data;
    final raw = body is List ? body : (body is Map ? body['data'] : null);
    final list = raw is List ? raw : const [];
    return list
        .map((e) => _DropdownOption.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  void _showSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _loadServices() async {
    setState(() => _loadingServices = true);
    try {
      final businesses = await _fetchOptions('/businesses');
      final hasil = await Future.wait(
        businesses.map((b) => _fetchOptions('/businesses/${b.id}/services')),
      );
      if (!mounted) return;
      setState(() {
        _services = hasil.expand((items) => items).toList();
        _loadingServices = false;
      });
    } catch (e) {
      if (mounted) setState(() => _loadingServices = false);
      _showSnackBar('Gagal memuat data layanan: $e');
    }
  }

  Future<void> _pilihTanggal() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _tanggal ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked == null) return;

    setState(() {
      _tanggal = picked;
      _tanggalCtrl.text = DateFormat('d MMM yyyy').format(picked);
    });
  }

  Future<void> _pilihJam() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _jam ?? TimeOfDay.now(),
    );
    if (picked == null || !mounted) return;

    setState(() {
      _jam = picked;
      _jamCtrl.text = picked.format(context);
    });
  }

  void _simpan() {
    if (!_formKey.currentState!.validate()) return;

    final startTime = DateTime(
      _tanggal!.year,
      _tanggal!.month,
      _tanggal!.day,
      _jam!.hour,
      _jam!.minute,
    );

    final data = Booking(
      id: widget.item?.id,
      serviceId: _serviceId,
      bookingDate: _tanggal,
      startTime: startTime,
      customerNotes: _catatanCtrl.text.trim(),
    );

    if (_isTambah) {
      context.read<BookingBloc>().add(BookingEventSave(data));
    } else {
      context.read<BookingBloc>().add(BookingEventUpdate(data));
    }
  }

  Widget _spinner() => const Padding(
        padding: EdgeInsets.all(12),
        child: SizedBox(
          width: 16,
          height: 16,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: BlocConsumer<BookingBloc, BookingState>(
        listener: (context, state) {
          if (state is BookingStateSaved) {
            _showSnackBar(state.message);
            context.pop(true);
          } else if (state is BookingStateError) {
            _showSnackBar(state.message);
          }
        },
        builder: (context, state) {
          final loading = state is BookingStateLoading;

          return Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (_isTambah) ...[
                  DropdownButtonFormField<int>(
                    initialValue: _serviceId,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: 'Layanan',
                      suffixIcon: _loadingServices ? _spinner() : null,
                    ),
                    items: _services
                        .map(
                          (s) => DropdownMenuItem(
                            value: s.id,
                            child: Text(s.name),
                          ),
                        )
                        .toList(),
                    onChanged: _loadingServices
                        ? null
                        : (v) => setState(() => _serviceId = v),
                    validator: (v) => v == null ? 'Pilih layanan' : null,
                  ),
                  const SizedBox(height: 12),
                ],
                TextFormField(
                  controller: _tanggalCtrl,
                  readOnly: true,
                  onTap: _pilihTanggal,
                  decoration: const InputDecoration(
                    labelText: 'Tanggal',
                    suffixIcon: Icon(Icons.calendar_today),
                  ),
                  validator: (_) => _tanggal == null ? 'Pilih tanggal' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _jamCtrl,
                  readOnly: true,
                  onTap: _pilihJam,
                  decoration: const InputDecoration(
                    labelText: 'Jam mulai',
                    suffixIcon: Icon(Icons.access_time),
                  ),
                  validator: (_) => _jam == null ? 'Pilih jam' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _catatanCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Catatan (opsional)',
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: loading ? null : () => context.pop(),
                        child: const Text('Batal'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        onPressed: loading ? null : _simpan,
                        child: Text(loading ? 'Menyimpan...' : 'Simpan'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
