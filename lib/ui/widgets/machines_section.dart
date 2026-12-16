import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:laundry_hub/domain/models/machine.dart';
import 'package:laundry_hub/logic/load_status.dart';
import 'package:laundry_hub/logic/machines/machines_cubit.dart';
import 'package:laundry_hub/logic/machines/machines_state.dart';
import 'package:laundry_hub/ui/theme/app_theme.dart';
import 'package:laundry_hub/ui/widgets/machine_card.dart';
import 'package:laundry_hub/ui/widgets/realtime_status_chip.dart';
import 'package:laundry_hub/ui/widgets/responsive_grid.dart';
import 'package:laundry_hub/ui/widgets/section_title.dart';
import 'package:laundry_hub/ui/widgets/stat_card.dart';
import 'package:laundry_hub/ui/widgets/state_views.dart';
import 'package:material_ui/material_ui.dart';

/// Статистика і сітка машин. Перемальовується лише у відповідь
/// на новий [MachinesState] (BlocBuilder замість FutureBuilder).
class MachinesSection extends StatelessWidget {
  const MachinesSection({
    required this.bookingsCount,
    required this.onMachineTap,
    super.key,
  });

  final int bookingsCount;
  final ValueChanged<Machine> onMachineTap;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MachinesCubit, MachinesState>(
      builder: (context, state) {
        if (state.status == LoadStatus.loading && state.machines.isEmpty) {
          return const LoadingView(label: 'Завантажуємо машини…');
        }
        if (state.status == LoadStatus.failure) {
          return ErrorView(
            message: state.error ?? 'Не вдалося завантажити дані',
            onRetry: context.read<MachinesCubit>().refresh,
          );
        }
        return _buildData(context, state);
      },
    );
  }

  Widget _buildData(BuildContext context, MachinesState state) {
    final cachedAt = state.cachedAt;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (cachedAt != null) CacheNotice(savedAt: cachedAt),
        ResponsiveGrid(
          minItemWidth: 150,
          children: [
            StatCard(
              value: '${state.freeCount}',
              label: 'Вільні машини',
              icon: Icons.check_circle_outline,
              color: AppTheme.free,
            ),
            StatCard(
              value: '$bookingsCount',
              label: 'Мої бронювання',
              icon: Icons.event_available,
              color: Theme.of(context).colorScheme.primary,
            ),
          ],
        ),
        const SectionTitle('Пральні машини'),
        RealtimeStatusChip(
          status: state.realtime,
          lastUpdate: state.lastUpdate,
        ),
        const SizedBox(height: 12),
        ResponsiveGrid(
          children: [
            for (final machine in state.machines)
              MachineCard(
                machine: machine,
                onTap: machine.status == MachineStatus.outOfOrder
                    ? null
                    : () => onMachineTap(machine),
              ),
          ],
        ),
      ],
    );
  }
}
