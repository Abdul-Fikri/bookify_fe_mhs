import 'package:bookify_fe_mhs/bloc/booking/booking_bloc.dart';
import 'package:bookify_fe_mhs/models/booking.dart';
import 'package:bookify_fe_mhs/services/api_client.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

class _Option {
  final int id;
  final String name;
  _Option(this.id, this.name);
}

class AddBookingPage extends StatefulWidget {
  const AddBookingPage({super.key});

  @override
  State<AddBookingPage> createState() => _AddBookingPageState();
}

class _AddBookingPageState extends State<AddBookingPage> {
  final _api = ApiClient();
  final _formKey = GlobalKey<FormState>();
  final _dateCtrl = TextEditingController();
  final _timeCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  List<_Option> _businesses = [];
  List<_Option> _services = [];
  int? _businessId;
  int? _serviceId;
  bool _loadingBusinesses = true;
  bool _loadingServices = false;

  DateTime? _date;
  TimeOfDay? _time;

  @override
  void initState() {
    super.initState();
    _loadBusinesses();
  }

  @override
  void dispose() {
    _dateCtrl.dispose();
    _timeCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<List<_Option>> _fetch(String path) async {
    final res = await _api.dio.get(path);
    final body = res.data;
    final list = body is List ? body : (body['data'] as List);
    return list
        .map((e) => _Option(e['id'] as int, (e['name'] ?? '-').toString()))
        .toList();
  }

  void _showError(Object e) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('Gagal memuat data: $e')));
  }

  Future<void> _loadBusinesses() async {
    try {
      final list = await _fetch(
        '/businesses',
      ); // sesuaikan dengan routes/api.go
      if (!mounted) return;
      setState(() {
        _businesses = list;
        _loadingBusinesses = false;
      });
    } catch (e) {
      if (mounted) setState(() => _loadingBusinesses = false);
      _showError(e);
    }
  }

  Future<void> _onBusinessChanged(int? id) async {
    setState(() {
      _businessId = id;
      _serviceId = null;
      _services = [];
      _loadingServices = id != null;
    });
    if (id == null) return;
    try {
      final list = await _fetch('/businesses/$id/services');
      if (!mounted) return;
      setState(() {
        _services = list;
        _loadingServices = false;
      });
    } catch (e) {
      if (mounted) setState(() => _loadingServices = false);
      _showError(e);
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        _date = picked;
        _dateCtrl.text = DateFormat('d MMM yyyy').format(picked);
      });
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _time ?? TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() {
        _time = picked;
        _timeCtrl.text = picked.format(context);
      });
    }
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final start = DateTime(
      _date!.year,
      _date!.month,
      _date!.day,
      _time!.hour,
      _time!.minute,
    );
    context.read<BookingBloc>().add(
      BookingEventSave(
        Booking(
          serviceId: _serviceId,
          bookingDate: _date,
          startTime: start,
          customerNotes: _notesCtrl.text.trim(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Buat Booking')),
      body: BlocConsumer<BookingBloc, BookingState>(
        listener: (context, state) {
          if (state is BookingStateSaved) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(state.message)));
            context.pop(true);
          } else if (state is BookingStateError) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(state.message)));
          }
        },
        builder: (context, state) {
          final saving = state is BookingStateLoading;
          return Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                DropdownButtonFormField<int>(
                  initialValue: _businessId,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: 'Bisnis',
                    suffixIcon: _loadingBusinesses
                        ? const Padding(
                            padding: EdgeInsets.all(12),
                            child: SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          )
                        : null,
                  ),
                  items: _businesses
                      .map(
                        (b) =>
                            DropdownMenuItem(value: b.id, child: Text(b.name)),
                      )
                      .toList(),
                  onChanged: _onBusinessChanged,
                  validator: (v) => v == null ? 'Pilih bisnis' : null,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<int>(
                  key: ValueKey(_businessId), // reset saat bisnis berganti
                  initialValue: _serviceId,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: 'Layanan',
                    helperText: _businessId == null
                        ? 'Pilih bisnis dulu'
                        : null,
                    suffixIcon: _loadingServices
                        ? const Padding(
                            padding: EdgeInsets.all(12),
                            child: SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          )
                        : null,
                  ),
                  items: _services
                      .map(
                        (s) =>
                            DropdownMenuItem(value: s.id, child: Text(s.name)),
                      )
                      .toList(),
                  onChanged: _businessId == null
                      ? null
                      : (v) => setState(() => _serviceId = v),
                  validator: (v) => v == null ? 'Pilih layanan' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _dateCtrl,
                  readOnly: true,
                  onTap: _pickDate,
                  decoration: const InputDecoration(
                    labelText: 'Tanggal',
                    suffixIcon: Icon(Icons.calendar_today),
                  ),
                  validator: (_) => _date == null ? 'Pilih tanggal' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _timeCtrl,
                  readOnly: true,
                  onTap: _pickTime,
                  decoration: const InputDecoration(
                    labelText: 'Jam mulai',
                    suffixIcon: Icon(Icons.access_time),
                  ),
                  validator: (_) => _time == null ? 'Pilih jam' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _notesCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Catatan (opsional)',
                  ),
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: saving ? null : _submit,
                  child: saving
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Simpan'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
