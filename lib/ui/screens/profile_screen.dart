import 'package:laundry_hub/domain/models/user.dart';
import 'package:laundry_hub/domain/repositories/auth_repository.dart';
import 'package:laundry_hub/ui/routes/app_routes.dart';
import 'package:laundry_hub/ui/widgets/centered_body.dart';
import 'package:laundry_hub/ui/widgets/feedback.dart';
import 'package:laundry_hub/ui/widgets/info_tile.dart';
import 'package:laundry_hub/ui/widgets/profile_header.dart';
import 'package:laundry_hub/ui/widgets/state_views.dart';
import 'package:material_ui/material_ui.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({required this.authRepository, super.key});

  final IAuthRepository authRepository;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  /// Профіль читається з локального кешу (працює і без інтернету).
  /// Future створюється один раз — не в build().
  late final Future<User?> _userFuture = widget.authRepository.currentUser();
  bool _isLoggingOut = false;

  Future<void> _logout() async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Вийти з акаунта?',
      message: 'Ви зможете увійти знову зі своїм email і паролем.',
      confirmLabel: 'Вийти',
    );
    if (!confirmed || !mounted) return;

    setState(() {
      _isLoggingOut = true;
    });
    await widget.authRepository.logout();
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil<void>(
      context,
      AppRoutes.login,
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Профіль')),
      body: FutureBuilder<User?>(
        future: _userFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final user = snapshot.data;
          if (snapshot.hasError || user == null) {
            return ErrorView(
              message: 'Не вдалося завантажити профіль',
              onRetry: () => Navigator.pushNamedAndRemoveUntil<void>(
                context,
                AppRoutes.login,
                (_) => false,
              ),
            );
          }
          return _buildProfile(user);
        },
      ),
    );
  }

  Widget _buildProfile(User user) {
    return CenteredBody(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ProfileHeader(name: user.name, email: user.email),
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
            onPressed: _isLoggingOut ? null : _logout,
            icon: const Icon(Icons.logout),
            label: const Text('Вийти'),
          ),
        ],
      ),
    );
  }
}
