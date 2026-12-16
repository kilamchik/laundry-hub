import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:laundry_hub/logic/auth/auth_cubit.dart';
import 'package:laundry_hub/logic/auth/auth_state.dart';
import 'package:laundry_hub/ui/widgets/feedback.dart';
import 'package:material_ui/material_ui.dart';

/// Реагує на [AuthState] для екранів входу та реєстрації:
/// успіх — навігація, помилка — SnackBar.
///
/// Спрацьовує лише на верхньому екрані стеку, щоб вхід і реєстрація
/// (обидва в стеку) не обробляли одну подію двічі.
class AuthStateListener extends StatelessWidget {
  const AuthStateListener({
    required this.onAuthenticated,
    required this.child,
    super.key,
  });

  final ValueChanged<BuildContext> onAuthenticated;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        if (!(ModalRoute.of(context)?.isCurrent ?? false)) return;
        if (state is Authenticated) {
          onAuthenticated(context);
          return;
        }
        final error = state is Unauthenticated ? state.error : null;
        if (error != null) showAppSnackBar(context, error, isError: true);
      },
      child: child,
    );
  }
}
