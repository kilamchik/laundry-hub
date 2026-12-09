import 'package:laundry_hub/ui/routes/app_routes.dart';
import 'package:laundry_hub/ui/widgets/feedback.dart';
import 'package:material_ui/material_ui.dart';

/// AppBar головного екрана: індикатор завантаження і кнопка профілю.
class MainAppBar extends StatelessWidget implements PreferredSizeWidget {
  const MainAppBar({required this.isLoading, super.key});

  final bool isLoading;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: const Text('LaundryHub'),
      actions: [
        if (isLoading) const AppBarSpinner(),
        IconButton(
          tooltip: 'Профіль',
          icon: const Icon(Icons.account_circle_outlined),
          onPressed: () =>
              Navigator.pushNamed<void>(context, AppRoutes.profile),
        ),
      ],
    );
  }
}
