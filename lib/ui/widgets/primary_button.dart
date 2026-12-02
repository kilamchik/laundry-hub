import 'package:laundry_hub/ui/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Основна кнопка на всю ширину.
///
/// Під час [isLoading] показує індикатор і блокує повторне натискання.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    required this.label,
    required this.onPressed,
    super.key,
    this.icon,
    this.isLoading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final style = FilledButton.styleFrom(
      minimumSize: const Size.fromHeight(52),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radius),
      ),
    );
    final iconData = icon;

    if (isLoading) {
      return FilledButton(
        onPressed: null,
        style: style,
        child: const SizedBox.square(
          dimension: 22,
          child: CircularProgressIndicator(strokeWidth: 2.5),
        ),
      );
    }
    if (iconData == null) {
      return FilledButton(
        onPressed: onPressed,
        style: style,
        child: Text(label),
      );
    }
    return FilledButton.icon(
      onPressed: onPressed,
      style: style,
      icon: Icon(iconData),
      label: Text(label),
    );
  }
}
