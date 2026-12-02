import 'package:material_ui/material_ui.dart';

/// Спільний каркас для екранів входу та реєстрації.
///
/// Центрує форму, обмежує її ширину на планшетах і додає прокрутку,
/// щоб не було overflow, коли відкрита клавіатура.
class AuthLayout extends StatelessWidget {
  const AuthLayout({required this.header, required this.children, super.key});

  final Widget header;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  header,
                  const SizedBox(height: 32),
                  for (final child in children) ...[
                    child,
                    const SizedBox(height: 16),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
