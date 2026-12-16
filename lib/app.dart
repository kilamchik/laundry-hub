import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:laundry_hub/di/injection.dart';
import 'package:laundry_hub/logic/auth/auth_cubit.dart';
import 'package:laundry_hub/logic/network/network_cubit.dart';
import 'package:laundry_hub/ui/routes/app_router.dart';
import 'package:laundry_hub/ui/routes/app_routes.dart';
import 'package:laundry_hub/ui/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Корінь застосунку. Глобальні Cubit-и (сесія, мережа) доступні
/// на всіх екранах; залежності для них бере DI-контейнер [getIt].
class LaundryHubApp extends StatelessWidget {
  const LaundryHubApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => AuthCubit(getIt(), getIt())..checkSession(),
        ),
        BlocProvider(create: (_) => NetworkCubit(getIt())),
      ],
      child: MaterialApp(
        title: 'LaundryHub',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        initialRoute: AppRoutes.splash,
        routes: AppRouter.routes,
      ),
    );
  }
}
