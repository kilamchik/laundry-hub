import 'package:laundry_hub/models/booking.dart';
import 'package:laundry_hub/utils/date_format.dart';
import 'package:material_ui/material_ui.dart';

/// Рядок з бронюванням користувача.
class BookingTile extends StatelessWidget {
  const BookingTile({required this.booking, super.key, this.trailing});

  final Booking booking;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: const CircleAvatar(child: Icon(Icons.event_available)),
        title: Text(booking.machineName),
        subtitle: Text(
          '${formatDateTime(booking.start)} · '
          '${booking.durationMinutes} хв',
        ),
        trailing: trailing,
      ),
    );
  }
}
