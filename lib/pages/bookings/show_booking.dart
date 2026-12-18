import 'package:bookify_fe_mhs/bloc/booking/booking_bloc.dart';
import 'package:bookify_fe_mhs/models/booking.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'edit_booking_page.dart';

class BookingDetailPage extends StatelessWidget {
  final Booking item;
  const BookingDetailPage({super.key, required this.item});

  Widget _row(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
                width: 110,
                child: Text(label, style: const TextStyle(color: Colors.grey))),
            Expanded(child: Text(value)),
          ],
        ),
      );

  Future<void> _cancel(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Batalkan booking?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Tidak')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Ya, batalkan')),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      context.read<BookingBloc>().add(BookingEventCancel(item.id!));
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final date = item.bookingDate == null
        ? '-'
        : DateFormat('d MMMM yyyy').format(item.bookingDate!);
    final time = item.startTime == null
        ? '-'
        : DateFormat('HH:mm').format(item.startTime!.toLocal());

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Booking')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _row('Tanggal', date),
            _row('Jam mulai', time),
            _row('Catatan', item.customerNotes?.isNotEmpty == true ? item.customerNotes! : '-'),
            const Spacer(),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () async {
                      final saved = await Navigator.push<bool>(
                        context,
                        MaterialPageRoute(builder: (_) => EditBookingPage(item: item)),
                      );
                      if (saved == true && context.mounted) Navigator.pop(context);
                    },
                    child: const Text('Ubah'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: item.id == null ? null : () => _cancel(context),
                    child: const Text('Batalkan'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}