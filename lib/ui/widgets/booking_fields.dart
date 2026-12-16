import 'package:laundry_hub/domain/models/machine.dart';
import 'package:laundry_hub/ui/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Випадаючий список пральних машин для форми бронювання.
class MachineDropdown extends StatelessWidget {
  const MachineDropdown({
    required this.machines,
    required this.value,
    required this.onChanged,
    super.key,
    this.errorText,
  });

  final List<Machine> machines;
  final String? value;
  final ValueChanged<String?> onChanged;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      isExpanded: true,
      decoration: AppTheme.input(
        'Пральна машина',
        Icons.local_laundry_service,
        errorText: errorText,
      ),
      items: [
        for (final machine in machines)
          DropdownMenuItem<String>(
            value: machine.id,
            child: Text(
              '${machine.name} · поверх ${machine.floor}',
              overflow: TextOverflow.ellipsis,
            ),
          ),
      ],
      onChanged: onChanged,
    );
  }
}

/// Випадаючий список тривалості прання.
class DurationDropdown extends StatelessWidget {
  const DurationDropdown({
    required this.value,
    required this.onChanged,
    super.key,
  });

  static const List<int> options = [30, 45, 60, 90];

  final int value;
  final ValueChanged<int?> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<int>(
      initialValue: value,
      decoration: AppTheme.input('Тривалість', Icons.timer),
      items: [
        for (final minutes in options)
          DropdownMenuItem<int>(value: minutes, child: Text('$minutes хв')),
      ],
      onChanged: onChanged,
    );
  }
}
