import 'package:laundry_hub/domain/repositories/auth_repository.dart';
import 'package:laundry_hub/domain/services/connectivity_service.dart';
import 'package:laundry_hub/domain/validators.dart';
import 'package:laundry_hub/ui/routes/app_routes.dart';
import 'package:laundry_hub/ui/widgets/app_text_field.dart';
import 'package:laundry_hub/ui/widgets/auth_header.dart';
import 'package:laundry_hub/ui/widgets/auth_layout.dart';
import 'package:laundry_hub/ui/widgets/feedback.dart';
import 'package:laundry_hub/ui/widgets/primary_button.dart';
import 'package:material_ui/material_ui.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({
    required this.authRepository,
    required this.connectivity,
    super.key,
  });

  final IAuthRepository authRepository;
  final IConnectivityService connectivity;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() {
      _isLoading = true;
    });
    if (!await widget.connectivity.isOnline()) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });
      showAppSnackBar(
        context,
        'Немає інтернету. Перевірте зʼєднання і спробуйте ще раз',
        isError: true,
      );
      return;
    }
    try {
      await widget.authRepository.login(
        email: _email.text,
        password: _password.text,
      );
      if (!mounted) return;
      Navigator.pushReplacementNamed<void, void>(context, AppRoutes.home);
    } on AuthException catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });
      showAppSnackBar(context, error.message, isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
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
            validator: (value) => Validators.notEmpty(value, 'Введіть пароль'),
            obscureText: true,
          ),
          PrimaryButton(
            label: 'Увійти',
            icon: Icons.login,
            isLoading: _isLoading,
            onPressed: _submit,
          ),
          TextButton(
            onPressed: _isLoading
                ? null
                : () => Navigator.pushNamed<void>(context, AppRoutes.register),
            child: const Text('Немає акаунта? Зареєструватися'),
          ),
        ],
      ),
    );
  }
}
