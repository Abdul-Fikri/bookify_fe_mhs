import 'package:material_ui/material_ui.dart';

import '../../models/booking.dart';
import '_form_booking.dart';

class EditBookingPage extends StatelessWidget {
  final Booking item;

  const EditBookingPage({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return FormBooking(title: 'Edit Booking', item: item);
  }
}
