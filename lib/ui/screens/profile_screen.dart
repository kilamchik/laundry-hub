import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:laundry_hub/domain/models/user.dart';
import 'package:laundry_hub/logic/auth/auth_cubit.dart';
import 'package:laundry_hub/logic/auth/auth_state.dart';
import 'package:laundry_hub/logic/flashlight/flashlight_cubit.dart';
import 'package:laundry_hub/ui/routes/app_routes.dart';
import 'package:laundry_hub/ui/widgets/centered_body.dart';
import 'package:laundry_hub/ui/widgets/feedback.dart';
import 'package:laundry_hub/ui/widgets/info_tile.dart';
import 'package:laundry_hub/ui/widgets/profile_header.dart';
import 'package:material_ui/material_ui.dart';

/// Профіль: дані беруться зі стану [AuthCubit], вихід — через Cubit.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _logout(BuildContext context) async {
    final auth = context.read<AuthCubit>();
    final confirmed = await showConfirmDialog(
      context,
      title: 'Вийти з акаунта?',
      message: 'Ви зможете увійти знову зі своїм email і паролем.',
      confirmLabel: 'Вийти',
    );
    if (confirmed) await auth.logout();
  }

  /// Реакція на Easter egg: SnackBar при успіху, діалог — якщо
  /// ліхтарик недоступний (iOS, емулятор, пристрій без спалаху).
  void _onFlashlight(BuildContext context, FlashlightState state) {
    final error = state.error;
    if (error != null) {
      showInfoDialog(
        context,
        icon: Icons.flashlight_off,
        title: 'Ліхтарик недоступний',
        message: error,
      );
      return;
    }
    showAppSnackBar(
      context,
      state.isOn ? 'Ліхтарик увімкнено 🔦' : 'Ліхтарик вимкнено',
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<FlashlightCubit, FlashlightState>(
      listener: _onFlashlight,
      child: _buildAuth(context),
    );
  }

  Widget _buildAuth(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
      listenWhen: (_, state) => state is Unauthenticated,
      listener: (context, _) => Navigator.pushNamedAndRemoveUntil<void>(
        context,
        AppRoutes.login,
        (_) => false,
      ),
      builder: (context, state) {
        final user = state.user;
        return Scaffold(
          appBar: AppBar(title: const Text('Профіль')),
          body: user == null
              ? const Center(child: CircularProgressIndicator())
              : _buildProfile(context, user),
        );
      },
    );
  }

  Widget _buildProfile(BuildContext context, User user) {
    return CenteredBody(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ProfileHeader(
            name: user.name,
            email: user.email,
            highlighted: context.select(
              (FlashlightCubit cubit) => cubit.state.isOn,
            ),
            onAvatarLongPress: context.read<FlashlightCubit>().toggle,
          ),
          const SizedBox(height: 24),
          Card(
            child: Column(
              children: [
                InfoTile(
                  icon: Icons.email_outlined,
                  label: 'Email',
                  value: user.email,
                ),
                InfoTile(
                  icon: Icons.apartment_outlined,
                  label: 'Гуртожиток і кімната',
                  value: user.room,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
            ),
            onPressed: () => _logout(context),
            icon: const Icon(Icons.logout),
            label: const Text('Вийти'),
          ),
        ],
      ),
    );
  }
}
