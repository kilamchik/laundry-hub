import 'package:laundry_hub/mock/mock_data.dart';
import 'package:laundry_hub/routes/app_routes.dart';
import 'package:laundry_hub/theme/app_theme.dart';
import 'package:laundry_hub/widgets/info_tile.dart';
import 'package:laundry_hub/widgets/profile_header.dart';
import 'package:material_ui/material_ui.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const user = MockData.user;

    return Scaffold(
      appBar: AppBar(title: const Text('Профіль')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ProfileHeader(name: user.name, email: user.email),
                  const SizedBox(height: 24),
                  Card(
                    child: Column(
                      children: [
                        InfoTile(
                          icon: Icons.apartment_outlined,
                          label: 'Гуртожиток',
                          value: user.dormitory,
                        ),
                        InfoTile(
                          icon: Icons.meeting_room_outlined,
                          label: 'Кімната',
                          value: user.room,
                        ),
                        const InfoTile(
                          icon: Icons.local_laundry_service,
                          label: 'Прань цього місяця',
                          value: '7',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                    ),
                    onPressed: () => Navigator.pushNamedAndRemoveUntil<void>(
                      context,
                      AppRoutes.login,
                      (_) => false,
                    ),
                    icon: const Icon(Icons.logout),
                    label: const Text('Вийти'),
                  ),
                  const SizedBox(height: AppTheme.gap),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
