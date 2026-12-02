import 'package:laundry_hub/routes/app_routes.dart';
import 'package:laundry_hub/widgets/app_text_field.dart';
import 'package:laundry_hub/widgets/auth_header.dart';
import 'package:laundry_hub/widgets/auth_layout.dart';
import 'package:laundry_hub/widgets/primary_button.dart';
import 'package:material_ui/material_ui.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      header: const AuthHeader(
        title: 'Вхід у LaundryHub',
        subtitle: 'Бронюй пральні машини без черг',
      ),
      children: [
        const AppTextField(
          label: 'Email',
          icon: Icons.email_outlined,
          keyboardType: TextInputType.emailAddress,
        ),
        const AppTextField(
          label: 'Пароль',
          icon: Icons.lock_outline,
          obscureText: true,
        ),
        PrimaryButton(
          label: 'Увійти',
          icon: Icons.login,
          onPressed: () => Navigator.pushReplacementNamed<void, void>(
            context,
            AppRoutes.home,
          ),
        ),
        TextButton(
          onPressed: () =>
              Navigator.pushNamed<void>(context, AppRoutes.register),
          child: const Text('Немає акаунта? Зареєструватися'),
        ),
      ],
    );
  }
}
