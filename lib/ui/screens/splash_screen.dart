import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:laundry_hub/logic/auth/auth_cubit.dart';
import 'package:laundry_hub/logic/auth/auth_state.dart';
import 'package:laundry_hub/ui/routes/app_routes.dart';
import 'package:material_ui/material_ui.dart';

/// Стартовий екран. AuthCubit перевіряє сесію (автологін),
/// а екран лише реагує на результат.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        final route = switch (state) {
          Authenticated() => AppRoutes.home,
          Unauthenticated() => AppRoutes.login,
          AuthInitial() || AuthLoading() => null,
        };
        if (route != null) {
          Navigator.pushReplacementNamed<void, void>(context, route);
        }
      },
      child: Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.local_laundry_service,
                size: 72,
                color: colors.primary,
              ),
              const SizedBox(height: 16),
              const Text('LaundryHub'),
              const SizedBox(height: 24),
              const CircularProgressIndicator(),
            ],
          ),
        ),
      ),
    );
  }
}
