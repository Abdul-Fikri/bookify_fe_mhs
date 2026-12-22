import 'package:bookify_fe_mhs/models/booking.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

class BookingForm extends StatefulWidget {
  final Booking? item;
  final int? serviceId;
  final String submitLabel;
  final void Function(Booking booking) onSubmit;

  const BookingForm({
    super.key,
    this.item,
    this.serviceId,
    required this.submitLabel,
    required this.onSubmit,
  });

  @override
  State<BookingForm> createState() => _BookingFormState();
}

class _BookingFormState extends State<BookingForm> {
  final _formKey = GlobalKey<FormState>();
  DateTime? _date;
  TimeOfDay? _time;
  final _dateCtrl = TextEditingController();
  final _timeCtrl = TextEditingController();
  late final _notesCtrl =
      TextEditingController(text: widget.item?.customerNotes ?? '');

  @override
  void initState() {
    super.initState();
    _date = widget.item?.bookingDate;
    final st = widget.item?.startTime?.toLocal();
    if (st != null) _time = TimeOfDay.fromDateTime(st);
    _dateCtrl.text = _date == null ? '' : DateFormat('d MMM yyyy').format(_date!);
    _timeCtrl.text = st == null ? '' : DateFormat('HH:mm').format(st);
  }

  @override
  void dispose() {
    _dateCtrl.dispose();
    _timeCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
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
        _date!.year, _date!.month, _date!.day, _time!.hour, _time!.minute);
    widget.onSubmit(Booking(
      id: widget.item?.id,
      serviceId: widget.serviceId ?? widget.item?.serviceId,
      bookingDate: _date,
      startTime: start,
      customerNotes: _notesCtrl.text.trim(),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextFormField(
            controller: _dateCtrl,
            readOnly: true,
            onTap: _pickDate,
            decoration: const InputDecoration(
                labelText: 'Tanggal', suffixIcon: Icon(Icons.calendar_today)),
            validator: (_) => _date == null ? 'Pilih tanggal' : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _timeCtrl,
            readOnly: true,
            onTap: _pickTime,
            decoration: const InputDecoration(
                labelText: 'Jam mulai', suffixIcon: Icon(Icons.access_time)),
            validator: (_) => _time == null ? 'Pilih jam' : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _notesCtrl,
            maxLines: 3,
            decoration: const InputDecoration(labelText: 'Catatan (opsional)'),
          ),
          const SizedBox(height: 24),
          FilledButton(onPressed: _submit, child: Text(widget.submitLabel)),
        ],
      ),
    );
  }
}