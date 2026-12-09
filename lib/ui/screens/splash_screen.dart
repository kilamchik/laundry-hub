import 'package:laundry_hub/domain/repositories/auth_repository.dart';
import 'package:laundry_hub/ui/routes/app_routes.dart';
import 'package:material_ui/material_ui.dart';

/// Стартовий екран: перевіряє збережену сесію (автологін).
///
/// Сесія локальна, тому автологін працює і без інтернету —
/// попередження про офлайн покаже вже головний екран.
class SplashScreen extends StatefulWidget {
  const SplashScreen({required this.authRepository, super.key});

  final IAuthRepository authRepository;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _route();
  }

  Future<void> _route() async {
    final user = await widget.authRepository.currentUser();
    if (!mounted) return;
    Navigator.pushReplacementNamed<void, void>(
      context,
      user == null ? AppRoutes.login : AppRoutes.home,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.local_laundry_service, size: 72, color: colors.primary),
            const SizedBox(height: 16),
            const Text('LaundryHub'),
            const SizedBox(height: 24),
            const CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}
