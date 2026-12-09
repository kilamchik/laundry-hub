import 'package:material_ui/material_ui.dart';

/// Адаптивна сітка: кількість колонок залежить від доступної ширини.
///
/// Телефон (~375dp) — 2 колонки, планшет (~800dp+) — 4 і більше.
class ResponsiveGrid extends StatelessWidget {
  const ResponsiveGrid({
    required this.children,
    super.key,
    this.minItemWidth = 160,
    this.spacing = 12,
  });

  final List<Widget> children;
  final double minItemWidth;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final columns = ((width + spacing) / (minItemWidth + spacing))
            .floor()
            .clamp(1, 6);
        final itemWidth = ((width - spacing * (columns - 1)) / columns)
            .floorToDouble();

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final child in children)
              SizedBox(width: itemWidth, child: child),
          ],
        );
      },
    );
  }
}
