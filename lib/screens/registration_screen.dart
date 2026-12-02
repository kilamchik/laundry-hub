import 'package:laundry_hub/routes/app_routes.dart';
import 'package:laundry_hub/widgets/app_text_field.dart';
import 'package:laundry_hub/widgets/auth_header.dart';
import 'package:laundry_hub/widgets/auth_layout.dart';
import 'package:laundry_hub/widgets/primary_button.dart';
import 'package:material_ui/material_ui.dart';

class RegistrationScreen extends StatelessWidget {
  const RegistrationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      header: const AuthHeader(
        title: 'Реєстрація',
        subtitle: 'Створи акаунт, щоб бронювати пральні машини',
      ),
      children: [
        const AppTextField(label: 'Повне імʼя', icon: Icons.person_outline),
        const AppTextField(
          label: 'Email',
          icon: Icons.email_outlined,
          keyboardType: TextInputType.emailAddress,
        ),
        const AppTextField(
          label: 'Гуртожиток і кімната',
          icon: Icons.apartment_outlined,
        ),
        const AppTextField(
          label: 'Пароль',
          icon: Icons.lock_outline,
          obscureText: true,
        ),
        const AppTextField(
          label: 'Повторіть пароль',
          icon: Icons.lock_reset,
          obscureText: true,
        ),
        PrimaryButton(
          label: 'Створити акаунт',
          icon: Icons.person_add_alt_1,
          onPressed: () => Navigator.pushNamedAndRemoveUntil<void>(
            context,
            AppRoutes.home,
            (_) => false,
          ),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Вже є акаунт? Увійти'),
        ),
      ],
    );
  }
}
