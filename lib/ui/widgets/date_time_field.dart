import 'package:laundry_hub/ui/theme/app_theme.dart';
import 'package:laundry_hub/ui/utils/date_format.dart';
import 'package:material_ui/material_ui.dart';

/// Поле вибору дати й часу: по тапу відкриває календар, потім годинник.
class DateTimeField extends StatelessWidget {
  const DateTimeField({
    required this.label,
    required this.value,
    required this.onChanged,
    super.key,
    this.errorText,
  });

  final String label;
  final DateTime? value;
  final ValueChanged<DateTime> onChanged;
  final String? errorText;

  Future<void> _pick(BuildContext context) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final current = value;
    final initial = current != null && current.isAfter(today) ? current : now;

    final date = await showDatePicker(
      context: context,
      firstDate: today,
      lastDate: today.add(const Duration(days: 30)),
      initialDate: initial,
    );
    if (date == null || !context.mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    if (time == null) return;
    onChanged(date.copyWith(hour: time.hour, minute: time.minute));
  }

  @override
  Widget build(BuildContext context) {
    final date = value;
    final text = date == null ? 'Натисніть, щоб обрати' : formatDateTime(date);

    return InkWell(
      onTap: () => _pick(context),
      borderRadius: BorderRadius.circular(AppTheme.radius),
      child: InputDecorator(
        decoration: AppTheme.input(label, Icons.schedule, errorText: errorText),
        child: Text(text),
      ),
    );
  }
}
