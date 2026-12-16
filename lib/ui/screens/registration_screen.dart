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
class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key});

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _name = TextEditingController();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _room = TextEditingController();
  final TextEditingController _password = TextEditingController();

  @override
  void dispose() {
    for (final controller in [_name, _email, _room, _password]) {
      controller.dispose();
    }
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    context.read<AuthCubit>().register(
      name: _name.text,
      email: _email.text,
      room: _room.text,
      password: _password.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.select(
      (AuthCubit cubit) => cubit.state is AuthLoading,
    );

    return AuthStateListener(
      onAuthenticated: (context) => Navigator.pushNamedAndRemoveUntil<void>(
        context,
        AppRoutes.home,
        (_) => false,
      ),
      child: Form(
        key: _formKey,
        child: AuthLayout(
          header: const AuthHeader(
            title: 'Реєстрація',
            subtitle: 'Створи акаунт, щоб бронювати пральні машини',
          ),
          children: [
            AppTextField(
              key: const Key('reg_name'),
              label: 'Повне імʼя',
              icon: Icons.person_outline,
              controller: _name,
              validator: Validators.name,
            ),
            AppTextField(
              key: const Key('reg_email'),
              label: 'Email',
              icon: Icons.email_outlined,
              controller: _email,
              validator: Validators.email,
              keyboardType: TextInputType.emailAddress,
            ),
            AppTextField(
              key: const Key('reg_room'),
              label: 'Гуртожиток і кімната',
              icon: Icons.apartment_outlined,
              controller: _room,
              validator: (value) =>
                  Validators.notEmpty(value, 'Вкажіть гуртожиток і кімнату'),
            ),
            AppTextField(
              key: const Key('reg_password'),
              label: 'Пароль',
              icon: Icons.lock_outline,
              controller: _password,
              validator: Validators.password,
              obscureText: true,
            ),
            AppTextField(
              key: const Key('reg_password_confirm'),
              label: 'Повторіть пароль',
              icon: Icons.lock_reset,
              validator: (value) =>
                  Validators.passwordConfirm(value, _password.text),
              obscureText: true,
            ),
            PrimaryButton(
              label: 'Створити акаунт',
              icon: Icons.person_add_alt_1,
              isLoading: isLoading,
              onPressed: _submit,
            ),
            TextButton(
              onPressed: isLoading ? null : () => Navigator.pop(context),
              child: const Text('Вже є акаунт? Увійти'),
            ),
          ],
        ),
      ),
    );
  }
}
