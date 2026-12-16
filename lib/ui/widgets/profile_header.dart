import 'package:material_ui/material_ui.dart';

/// Аватар з ініціалами, ім'я та email користувача.
///
/// [onAvatarLongPress] — прихований тригер (Easter egg).
class ProfileHeader extends StatelessWidget {
  const ProfileHeader({
    required this.name,
    required this.email,
    super.key,
    this.onAvatarLongPress,
    this.highlighted = false,
  });

  final String name;
  final String email;
  final VoidCallback? onAvatarLongPress;

  /// Підсвічує аватар (коли увімкнено ліхтарик).
  final bool highlighted;

  String get _initials => name
      .split(' ')
      .where((part) => part.isNotEmpty)
      .take(2)
      .map((part) => part[0].toUpperCase())
      .join();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        GestureDetector(
          key: const Key('profile_avatar'),
          onLongPress: onAvatarLongPress,
          child: CircleAvatar(
            radius: 44,
            backgroundColor: highlighted ? Colors.amber : null,
            child: Text(_initials, style: theme.textTheme.headlineSmall),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          name,
          textAlign: TextAlign.center,
          style: theme.textTheme.titleLarge,
        ),
        const SizedBox(height: 4),
        Text(
          email,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
