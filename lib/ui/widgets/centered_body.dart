import 'package:material_ui/material_ui.dart';

/// Тіло екрана: по центру, з прокруткою та обмеженою шириною
/// (щоб на планшеті форма не розтягувалась на весь екран).
class CenteredBody extends StatelessWidget {
  const CenteredBody({required this.child, super.key, this.maxWidth = 480});

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: child,
          ),
        ),
      ),
    );
  }
}
