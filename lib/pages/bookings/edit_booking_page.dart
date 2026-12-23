import 'package:bookify_fe_mhs/bloc/booking/booking_bloc.dart';
import 'package:bookify_fe_mhs/models/booking.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'booking_form.dart';

class EditBookingPage extends StatelessWidget {
  final Booking item;
  const EditBookingPage({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ubah Booking')),
      body: BlocListener<BookingBloc, BookingState>(
        listener: (context, state) {
          if (state is BookingStateSaved) Navigator.pop(context, true);
          if (state is BookingStateError) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(state.message)));
          }
        },
        child: BookingForm(
          item: item,
          submitLabel: 'Simpan perubahan',
          onSubmit: (b) => context.read<BookingBloc>().add(BookingEventUpdate(b)),
        ),
      ),
    );
  }
}