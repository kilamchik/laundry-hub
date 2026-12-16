import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:laundry_hub/domain/validators.dart';
import 'package:laundry_hub/logic/auth/auth_cubit.dart';
import 'package:laundry_hub/logic/auth/auth_state.dart';
import 'package:laundry_hub/ui/routes/app_routes.dart';
import 'package:laundry_hub/ui/widgets/app_text_field.dart';
import 'package:laundry_hub/ui/widgets/auth_header.dart';
import 'package:laundry_hub/ui/widgets/auth_layout.dart';
import 'package:laundry_hub/ui/widgets/auth_state_listener.dart';
import 'package:laundry_hub/ui/widgets/primary_button.dart';
import 'package:material_ui/material_ui.dart';

/// StatefulWidget лише для TextEditingController (локальний UI-стан).
/// Бізнес-логіка — в [AuthCubit], `setState` не використовується.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    context.read<AuthCubit>().login(
      email: _email.text,
      password: _password.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.select(
      (AuthCubit cubit) => cubit.state is AuthLoading,
    );

    return AuthStateListener(
      onAuthenticated: (context) =>
          Navigator.pushReplacementNamed<void, void>(context, AppRoutes.home),
      child: Form(
        key: _formKey,
        child: AuthLayout(
          header: const AuthHeader(
            title: 'Вхід у LaundryHub',
            subtitle: 'Бронюй пральні машини без черг',
          ),
          children: [
            AppTextField(
              key: const Key('login_email'),
              label: 'Email',
              icon: Icons.email_outlined,
              controller: _email,
              validator: Validators.email,
              keyboardType: TextInputType.emailAddress,
            ),
            AppTextField(
              key: const Key('login_password'),
              label: 'Пароль',
              icon: Icons.lock_outline,
              controller: _password,
              validator: (value) =>
                  Validators.notEmpty(value, 'Введіть пароль'),
              obscureText: true,
            ),
            PrimaryButton(
              label: 'Увійти',
              icon: Icons.login,
              isLoading: isLoading,
              onPressed: _submit,
            ),
            TextButton(
              onPressed: isLoading
                  ? null
                  : () =>
                        Navigator.pushNamed<void>(context, AppRoutes.register),
              child: const Text('Немає акаунта? Зареєструватися'),
            ),
          ],
        ),
      ),
    );
  }
}
