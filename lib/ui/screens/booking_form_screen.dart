import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:laundry_hub/domain/models/booking.dart';
import 'package:laundry_hub/domain/models/machine.dart';
import 'package:laundry_hub/logic/booking_form/booking_form_cubit.dart';
import 'package:laundry_hub/logic/booking_form/booking_form_state.dart';
import 'package:laundry_hub/ui/theme/app_theme.dart';
import 'package:laundry_hub/ui/widgets/booking_fields.dart';
import 'package:laundry_hub/ui/widgets/centered_body.dart';
import 'package:laundry_hub/ui/widgets/date_time_field.dart';
import 'package:laundry_hub/ui/widgets/primary_button.dart';
import 'package:material_ui/material_ui.dart';

/// Форма створення / редагування бронювання (StatelessWidget).
/// Стан полів і валідація — у [BookingFormCubit].
class BookingFormScreen extends StatelessWidget {
  const BookingFormScreen({required this.machines, super.key});

  final List<Machine> machines;

  /// Відкриває форму і повертає готове бронювання (або `null`).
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
        builder: (_) => BlocProvider(
          create: (_) => BookingFormCubit(
            userEmail: userEmail,
            machines: available,
            initial: initial,
            preselectedMachineId: preselectedMachineId,
          ),
          child: BookingFormScreen(machines: available),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<BookingFormCubit>();

    return BlocConsumer<BookingFormCubit, BookingFormState>(
      listenWhen: (previous, state) =>
          previous.result == null && state.result != null,
      listener: (context, state) => Navigator.pop(context, state.result),
      builder: (context, state) => Scaffold(
        appBar: AppBar(
          title: Text(
            cubit.isEdit ? 'Редагувати бронювання' : 'Нове бронювання',
          ),
        ),
        body: CenteredBody(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              MachineDropdown(
                machines: machines,
                value: state.machineId,
                errorText: state.machineError,
                onChanged: cubit.selectMachine,
              ),
              const SizedBox(height: AppTheme.gap),
              DateTimeField(
                label: 'Дата і час',
                value: state.start,
                errorText: state.startError,
                onChanged: cubit.selectStart,
              ),
              const SizedBox(height: AppTheme.gap),
              DurationDropdown(
                value: state.durationMinutes,
                onChanged: cubit.selectDuration,
              ),
              const SizedBox(height: 24),
              PrimaryButton(
                label: 'Зберегти',
                icon: Icons.check,
                onPressed: cubit.submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
