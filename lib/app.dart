import 'package:laundry_hub/routes/app_routes.dart';
import 'package:laundry_hub/screens/login_screen.dart';
import 'package:laundry_hub/screens/main_screen.dart';
import 'package:laundry_hub/screens/profile_screen.dart';
import 'package:laundry_hub/screens/registration_screen.dart';
import 'package:laundry_hub/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

class LaundryHubApp extends StatelessWidget {
  const LaundryHubApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LaundryHub',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      initialRoute: AppRoutes.login,
      routes: {
        AppRoutes.login: (_) => const LoginScreen(),
        AppRoutes.register: (_) => const RegistrationScreen(),
        AppRoutes.home: (_) => const MainScreen(),
        AppRoutes.profile: (_) => const ProfileScreen(),
      },
    );
  }
}
