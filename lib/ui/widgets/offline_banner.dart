import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:laundry_hub/logic/network/network_cubit.dart';
import 'package:material_ui/material_ui.dart';

/// Червона плашка вгорі екрана, поки [NetworkCubit] каже «офлайн».
class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final isOnline = context.watch<NetworkCubit>().state;
    if (isOnline) return const SizedBox.shrink();

    final colors = Theme.of(context).colorScheme;
    return ColoredBox(
      color: colors.error,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            Icon(Icons.wifi_off, color: colors.onError),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Немає інтернету. Обмежений режим: '
                'бронювання та оновлення машин недоступні.',
                style: TextStyle(color: colors.onError),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
