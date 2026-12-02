import 'package:laundry_hub/domain/repositories/auth_repository.dart';
import 'package:laundry_hub/domain/repositories/booking_repository.dart';
import 'package:laundry_hub/domain/repositories/machine_repository.dart';
import 'package:laundry_hub/ui/routes/app_routes.dart';
import 'package:laundry_hub/ui/screens/login_screen.dart';
import 'package:laundry_hub/ui/screens/main_screen.dart';
import 'package:laundry_hub/ui/screens/profile_screen.dart';
import 'package:laundry_hub/ui/screens/registration_screen.dart';
import 'package:laundry_hub/ui/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Корінь застосунку. Отримує репозиторії ззовні (через конструктор),
/// тому екрани залежать лише від абстракцій, а не від сховища.
class LaundryHubApp extends StatelessWidget {
  const LaundryHubApp({
    required this.authRepository,
    required this.bookingRepository,
    required this.machineRepository,
    super.key,
  });

  final IAuthRepository authRepository;
  final IBookingRepository bookingRepository;
  final IMachineRepository machineRepository;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LaundryHub',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      initialRoute: AppRoutes.login,
      routes: {
        AppRoutes.login: (_) => LoginScreen(authRepository: authRepository),
        AppRoutes.register: (_) =>
            RegistrationScreen(authRepository: authRepository),
        AppRoutes.home: (_) => MainScreen(
          authRepository: authRepository,
          bookingRepository: bookingRepository,
          machineRepository: machineRepository,
        ),
        AppRoutes.profile: (_) => ProfileScreen(authRepository: authRepository),
      },
    );
  }
}
