import 'package:laundry_hub/domain/repositories/auth_repository.dart';
import 'package:laundry_hub/domain/repositories/booking_repository.dart';
import 'package:laundry_hub/domain/repositories/machine_repository.dart';
import 'package:laundry_hub/domain/services/connectivity_service.dart';
import 'package:laundry_hub/domain/services/machine_status_service.dart';
import 'package:laundry_hub/ui/controllers/home_controller.dart';
import 'package:laundry_hub/ui/routes/app_routes.dart';
import 'package:laundry_hub/ui/screens/login_screen.dart';
import 'package:laundry_hub/ui/screens/main_screen.dart';
import 'package:laundry_hub/ui/screens/profile_screen.dart';
import 'package:laundry_hub/ui/screens/registration_screen.dart';
import 'package:laundry_hub/ui/screens/splash_screen.dart';
import 'package:laundry_hub/ui/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Корінь застосунку. Отримує залежності ззовні (через конструктор),
/// тому екрани залежать лише від абстракцій.
class LaundryHubApp extends StatelessWidget {
  const LaundryHubApp({
    required this.authRepository,
    required this.bookingRepository,
    required this.machineRepository,
    required this.connectivity,
    required this.machineStatus,
    super.key,
  });

  final IAuthRepository authRepository;
  final IBookingRepository bookingRepository;
  final IMachineRepository machineRepository;
  final IConnectivityService connectivity;
  final IMachineStatusService machineStatus;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LaundryHub',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      initialRoute: AppRoutes.splash,
      routes: {
        AppRoutes.splash: (_) => SplashScreen(authRepository: authRepository),
        AppRoutes.login: (_) => LoginScreen(
          authRepository: authRepository,
          connectivity: connectivity,
        ),
        AppRoutes.register: (_) => RegistrationScreen(
          authRepository: authRepository,
          connectivity: connectivity,
        ),
        AppRoutes.home: (_) => MainScreen(
          createController: () => HomeController(
            auth: authRepository,
            bookings: bookingRepository,
            machines: machineRepository,
            connectivity: connectivity,
            machineStatus: machineStatus,
          ),
        ),
        AppRoutes.profile: (_) => ProfileScreen(authRepository: authRepository),
      },
    );
  }
}
