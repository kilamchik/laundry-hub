import 'package:laundry_hub/domain/models/booking.dart';
import 'package:laundry_hub/domain/models/machine.dart';
import 'package:laundry_hub/domain/validators.dart';
import 'package:laundry_hub/ui/theme/app_theme.dart';
import 'package:laundry_hub/ui/widgets/booking_fields.dart';
import 'package:laundry_hub/ui/widgets/centered_body.dart';
import 'package:laundry_hub/ui/widgets/date_time_field.dart';
import 'package:laundry_hub/ui/widgets/primary_button.dart';
import 'package:material_ui/material_ui.dart';

/// Форма створення / редагування бронювання.
///
/// Повертає готовий [Booking] через `Navigator.pop`, а зберігає його
/// головний екран через репозиторій.
class BookingFormScreen extends StatefulWidget {
  const BookingFormScreen({
    required this.userEmail,
    required this.machines,
    super.key,
    this.initial,
    this.preselectedMachineId,
  });

  final String userEmail;
  final List<Machine> machines;
  final Booking? initial;
  final String? preselectedMachineId;

  /// Відкриває форму і повертає результат (або `null`, якщо скасовано).
  static Future<Booking?> open(
    BuildContext context, {
    required String userEmail,
    required List<Machine> machines,
    Booking? initial,
    String? preselectedMachineId,
  }) {
    final available = machines
        .where((machine) => machine.status != MachineStatus.outOfOrder)
        .toList();
    return Navigator.push<Booking>(
      context,
      MaterialPageRoute<Booking>(
        builder: (_) => BookingFormScreen(
          userEmail: userEmail,
          machines: available,
          initial: initial,
          preselectedMachineId: preselectedMachineId,
        ),
      ),
    );
  }

  @override
  State<BookingFormScreen> createState() => _BookingFormScreenState();
}

class _BookingFormScreenState extends State<BookingFormScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late String? _machineId =
      widget.initial?.machineId ?? widget.preselectedMachineId;
  late DateTime? _start = widget.initial?.start;
  late int _duration = widget.initial?.durationMinutes ?? 60;
  String? _startError;

  void _save() {
    final formValid = _formKey.currentState?.validate() ?? false;
    final startError = Validators.bookingStart(_start);
    setState(() {
      _startError = startError;
    });

    final start = _start;
    final machineId = _machineId;
    if (!formValid || startError != null) return;
    if (start == null || machineId == null) return;

    final machine = widget.machines.firstWhere((m) => m.id == machineId);
    Navigator.pop(
      context,
      Booking(
        id:
            widget.initial?.id ??
            DateTime.now().microsecondsSinceEpoch.toString(),
        userEmail: widget.userEmail,
        machineId: machine.id,
        machineName: machine.name,
        start: start,
        durationMinutes: _duration,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.initial != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Редагувати бронювання' : 'Нове бронювання'),
      ),
      body: CenteredBody(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              MachineDropdown(
                machines: widget.machines,
                value: _machineId,
                onChanged: (value) => setState(() {
                  _machineId = value;
                }),
              ),
              const SizedBox(height: AppTheme.gap),
              DateTimeField(
                label: 'Дата і час',
                value: _start,
                errorText: _startError,
                onChanged: (value) => setState(() {
                  _start = value;
                  _startError = null;
                }),
              ),
              const SizedBox(height: AppTheme.gap),
              DurationDropdown(
                value: _duration,
                onChanged: (value) => setState(() {
                  _duration = value ?? _duration;
                }),
              ),
              const SizedBox(height: 24),
              PrimaryButton(
                label: 'Зберегти',
                icon: Icons.check,
                onPressed: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
