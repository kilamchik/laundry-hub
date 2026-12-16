import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:laundry_hub/di/injection.dart';
import 'package:laundry_hub/logic/auth/auth_cubit.dart';
import 'package:laundry_hub/logic/bookings/bookings_cubit.dart';
import 'package:laundry_hub/logic/flashlight/flashlight_cubit.dart';
import 'package:laundry_hub/logic/machines/machines_cubit.dart';
import 'package:laundry_hub/ui/routes/app_routes.dart';
import 'package:laundry_hub/ui/screens/login_screen.dart';
import 'package:laundry_hub/ui/screens/main_screen.dart';
import 'package:laundry_hub/ui/screens/profile_screen.dart';
import 'package:laundry_hub/ui/screens/registration_screen.dart';
import 'package:laundry_hub/ui/screens/splash_screen.dart';
import 'package:material_ui/material_ui.dart';

/// Таблиця маршрутів застосунку.
abstract final class AppRouter {
  static Map<String, WidgetBuilder> get routes => {
    AppRoutes.splash: (_) => const SplashScreen(),
    AppRoutes.login: (_) => const LoginScreen(),
    AppRoutes.register: (_) => const RegistrationScreen(),
    AppRoutes.home: _home,
    AppRoutes.profile: (_) => BlocProvider(
      create: (_) => FlashlightCubit(getIt()),
      child: const ProfileScreen(),
    ),
  };

  /// Cubit-и головного екрана живуть, поки відкритий екран:
  /// при виході BlocProvider викличе close() — підписки та MQTT
  /// закриються автоматично.
  static Widget _home(BuildContext context) {
    final user = context.read<AuthCubit>().state.user;
    if (user == null) return const LoginScreen();

    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => MachinesCubit(getIt(), getIt(), getIt())..start(),
        ),
        BlocProvider(create: (_) => BookingsCubit(getIt(), user.email)..load()),
      ],
      child: MainScreen(user: user),
    );
  }
}
