import 'package:laundry_hub/domain/models/booking.dart';
import 'package:laundry_hub/ui/utils/date_format.dart';
import 'package:material_ui/material_ui.dart';

/// Рядок з бронюванням: тап — редагувати, кнопка — видалити.
class BookingTile extends StatelessWidget {
  const BookingTile({
    required this.booking,
    required this.onEdit,
    required this.onDelete,
    super.key,
  });

  final Booking booking;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        onTap: onEdit,
        leading: const CircleAvatar(child: Icon(Icons.event_available)),
        title: Text(booking.machineName),
        subtitle: Text(
          '${formatDateTime(booking.start)} · '
          '${booking.durationMinutes} хв',
        ),
        trailing: IconButton(
          key: Key('delete_${booking.id}'),
          tooltip: 'Скасувати бронювання',
          icon: const Icon(Icons.delete_outline),
          onPressed: onDelete,
        ),
      ),
    );
  }
}
