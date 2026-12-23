import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../models/booking.dart';

// ─── Format tanggal & jam ───────────────────────────────────────────────────

String formatTanggal(DateTime? date, {String pattern = 'd MMM yyyy'}) {
  if (date == null) return '-';
  return DateFormat(pattern).format(date);
}

String formatJam(DateTime? startTime) {
  if (startTime == null) return '-';
  return DateFormat('HH:mm').format(startTime.toLocal());
}

String formatJadwal(Booking item) {
  return '${formatTanggal(item.bookingDate)}, ${formatJam(item.startTime)}';
}

// ─── Dialog konfirmasi ──────────────────────────────────────────────────────

Future<bool> tanyaKonfirmasi(
  BuildContext context, {
  required String judul,
  required String tombolYa,
  String tombolBatal = 'Batal',
}) async {
  final ya = await showDialog<bool>(
    context: context,
    builder: (dialog) => AlertDialog(
      title: Text(judul),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialog, false),
          child: Text(tombolBatal),
        ),
        TextButton(
          onPressed: () => Navigator.pop(dialog, true),
          child: Text(tombolYa),
        ),
      ],
    ),
  );
  return ya == true;
}

// ─── Widget kecil yang dipakai ulang ────────────────────────────────────────

class BarisInfo extends StatelessWidget {
  final String label;
  final Object? nilai;

  const BarisInfo({super.key, required this.label, required this.nilai});

  @override
  Widget build(BuildContext context) {
    final teks = (nilai == null || '$nilai'.trim().isEmpty) ? '-' : '$nilai';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFE5E7EB))),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(label, style: const TextStyle(color: Colors.black54)),
          ),
          Expanded(
            flex: 3,
            child: Text(
              teks,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class ChipStatus extends StatelessWidget {
  final String? status;

  const ChipStatus({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final teks = (status ?? '').trim();
    if (teks.isEmpty) return const SizedBox.shrink();
    return Text(
      teks,
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}
