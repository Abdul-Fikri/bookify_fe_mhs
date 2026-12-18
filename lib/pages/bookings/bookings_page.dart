import 'package:bookify_fe_mhs/bloc/booking/booking_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../routes/router.dart';

class BookingsPage extends StatefulWidget {
  const BookingsPage({super.key});

  @override
  State<BookingsPage> createState() => _BookingsPageState();
}

class _BookingsPageState extends State<BookingsPage> {
  @override
  void initState() {
    super.initState();
    context.read<BookingBloc>().add(BookingEventLoadList());
  }

  Future<void> _confirmCancel(int id) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Batalkan booking?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Tidak')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Ya, batalkan')),
        ],
      ),
    );
    if (ok == true && mounted) {
      context.read<BookingBloc>().add(BookingEventCancel(id));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Booking Saya')),
      // Buat booking harus pilih service dulu, jadi arahkan ke halaman service
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.pushNamed(Routes.bookingAdd),
        icon: const Icon(Icons.add),
        label: const Text('Booking baru'),
      ),
      body: BlocConsumer<BookingBloc, BookingState>(
        listener: (context, state) {
          if (state is BookingStateError) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(state.message)));
          }
        },
        builder: (context, state) {
          if (state is BookingStateLoadedList) {
            if (state.list.isEmpty) {
              return const Center(child: Text('Belum ada booking'));
            }
            return RefreshIndicator(
              onRefresh: () async =>
                  context.read<BookingBloc>().add(BookingEventLoadList()),
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: state.list.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (_, i) {
                  final b = state.list[i];
                  final date = b.bookingDate == null
                      ? '-'
                      : DateFormat('d MMM yyyy').format(b.bookingDate!);
                  final time = b.startTime == null
                      ? '-'
                      : DateFormat('HH:mm').format(b.startTime!.toLocal());
                  return Card(
                    child: ListTile(
                      title: Text('$date, $time'),
                      subtitle: Text(b.customerNotes ?? ''),
                      trailing: IconButton(
                        tooltip: 'Batalkan',
                        icon: const Icon(Icons.cancel_outlined),
                        onPressed:
                            b.id == null ? null : () => _confirmCancel(b.id!),
                      ),
                    ),
                  );
                },
              ),
            );
          }
          if (state is BookingStateError) {
            return Center(
              child: FilledButton(
                onPressed: () =>
                    context.read<BookingBloc>().add(BookingEventLoadList()),
                child: const Text('Coba lagi'),
              ),
            );
          }
          return const Center(child: CircularProgressIndicator());
        },
      ),
    );
  }
}