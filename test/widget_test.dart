import 'package:flutter_test/flutter_test.dart';
import 'package:laundry_hub/app.dart';
import 'package:material_ui/material_ui.dart';

Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('login -> home -> profile -> logout', (tester) async {
    await tester.pumpWidget(const LaundryHubApp());
    expect(find.text('Вхід у LaundryHub'), findsOneWidget);

    await tapAndSettle(tester, find.text('Увійти'));
    expect(find.text('Пральні машини'), findsOneWidget);

    await tapAndSettle(tester, find.byTooltip('Профіль'));
    expect(find.text('Вийти'), findsOneWidget);

    await tapAndSettle(tester, find.text('Вийти'));
    expect(find.text('Вхід у LaundryHub'), findsOneWidget);
  });

  testWidgets('login -> registration -> back', (tester) async {
    await tester.pumpWidget(const LaundryHubApp());

    await tapAndSettle(tester, find.text('Немає акаунта? Зареєструватися'));
    expect(find.text('Створити акаунт'), findsOneWidget);

    await tapAndSettle(tester, find.text('Вже є акаунт? Увійти'));
    expect(find.text('Вхід у LaundryHub'), findsOneWidget);
  });

  const sizes = {'phone': Size(375, 667), 'tablet': Size(1024, 1366)};
  for (final MapEntry(key: name, value: size) in sizes.entries) {
    testWidgets('no overflow on $name', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const LaundryHubApp());
      await tapAndSettle(tester, find.text('Увійти'));
      await tapAndSettle(tester, find.byTooltip('Профіль'));

      expect(tester.takeException(), isNull);
    });
  }
}
