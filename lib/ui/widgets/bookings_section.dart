import 'package:laundry_hub/domain/models/booking.dart';
import 'package:laundry_hub/ui/widgets/booking_tile.dart';
import 'package:laundry_hub/ui/widgets/section_title.dart';
import 'package:material_ui/material_ui.dart';

/// Секція «Мої бронювання» з порожнім станом.
class BookingsSection extends StatelessWidget {
  const BookingsSection({
    required this.bookings,
    required this.onEdit,
    required this.onDelete,
    super.key,
  });

  final List<Booking> bookings;
  final ValueChanged<Booking> onEdit;
  final ValueChanged<Booking> onDelete;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionTitle('Мої бронювання'),
        if (bookings.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Text(
              'Бронювань поки немає.\n'
              'Натисни на вільну машину або «Забронювати».',
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium,
            ),
          ),
        for (final booking in bookings)
          BookingTile(
            booking: booking,
            onEdit: () => onEdit(booking),
            onDelete: () => onDelete(booking),
          ),
      ],
    );
  }
}
