import 'package:flutter_test/flutter_test.dart';
import 'package:laundry_hub/app.dart';
import 'package:laundry_hub/data/repositories/mock_machine_repository.dart';
import 'package:laundry_hub/domain/models/booking.dart';
import 'package:material_ui/material_ui.dart';

import 'fakes.dart';

const String email = 'oleh@student.ua';
const String password = 'password123';

Future<void> pumpApp(
  WidgetTester tester, {
  InMemoryAuthRepository? auth,
  InMemoryBookingRepository? bookings,
}) async {
  await tester.pumpWidget(
    LaundryHubApp(
      authRepository: auth ?? InMemoryAuthRepository(),
      bookingRepository: bookings ?? InMemoryBookingRepository(),
      machineRepository: const MockMachineRepository(),
    ),
  );
}

Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> enter(WidgetTester tester, String key, String text) async {
  final finder = find.byKey(Key(key));
  await tester.ensureVisible(finder);
  await tester.enterText(finder, text);
}

Future<void> login(WidgetTester tester, String pass) async {
  await enter(tester, 'login_email', email);
  await enter(tester, 'login_password', pass);
  await tapAndSettle(tester, find.text('Увійти'));
}

Future<void> register(WidgetTester tester) async {
  await tapAndSettle(tester, find.text('Немає акаунта? Зареєструватися'));
  await enter(tester, 'reg_name', 'Олег Коваленко');
  await enter(tester, 'reg_email', email);
  await enter(tester, 'reg_room', 'Гуртожиток №4, к. 312');
  await enter(tester, 'reg_password', password);
  await enter(tester, 'reg_password_confirm', password);
  await tapAndSettle(tester, find.text('Створити акаунт'));
}

void main() {
  testWidgets('registration validates input', (tester) async {
    await pumpApp(tester);
    await tapAndSettle(tester, find.text('Немає акаунта? Зареєструватися'));

    await enter(tester, 'reg_name', 'Олег2');
    await enter(tester, 'reg_email', 'oleh');
    await enter(tester, 'reg_password', 'short');
    await tapAndSettle(tester, find.text('Створити акаунт'));

    expect(find.text('Імʼя не може містити цифри'), findsOneWidget);
    expect(find.text('Email має містити @ і домен'), findsOneWidget);
    expect(
      find.text('Пароль має містити щонайменше 8 символів'),
      findsOneWidget,
    );
    expect(find.text('Створити акаунт'), findsOneWidget);
  });

  testWidgets('register, logout, wrong and correct login', (tester) async {
    await pumpApp(tester);
    await register(tester);
    expect(find.text('Привіт, Олег!'), findsOneWidget);

    await tapAndSettle(tester, find.byTooltip('Профіль'));
    expect(find.text('Гуртожиток №4, к. 312'), findsOneWidget);
    await tapAndSettle(tester, find.text('Вийти'));
    await tapAndSettle(tester, find.widgetWithText(FilledButton, 'Вийти'));

    await login(tester, 'wrongpass1');
    expect(find.text('Невірний email або пароль'), findsOneWidget);
    expect(find.text('Привіт, Олег!'), findsNothing);

    await login(tester, password);
    expect(find.text('Привіт, Олег!'), findsOneWidget);
  });

  testWidgets('booking can be deleted', (tester) async {
    final auth = InMemoryAuthRepository();
    await auth.register(
      name: 'Олег',
      email: email,
      room: '312',
      password: password,
    );
    final bookings = InMemoryBookingRepository([
      Booking(
        id: 'b1',
        userEmail: email,
        machineId: 'm1',
        machineName: 'Пралка №1',
        start: DateTime(2030, 1, 1, 10),
        durationMinutes: 60,
      ),
    ]);

    await pumpApp(tester, auth: auth, bookings: bookings);
    await login(tester, password);
    expect(find.byKey(const Key('delete_b1')), findsOneWidget);

    await tapAndSettle(tester, find.byKey(const Key('delete_b1')));
    await tapAndSettle(tester, find.text('Так, скасувати'));

    expect(find.byKey(const Key('delete_b1')), findsNothing);
    expect(find.text('Бронювання скасовано'), findsOneWidget);
  });

  testWidgets('booking form requires machine and time', (tester) async {
    await pumpApp(tester);
    await register(tester);

    await tapAndSettle(tester, find.text('Забронювати'));
    await tapAndSettle(tester, find.text('Зберегти'));

    expect(find.text('Оберіть машину'), findsOneWidget);
    expect(find.text('Оберіть дату й час'), findsOneWidget);
  });

  const sizes = {'phone': Size(375, 667), 'tablet': Size(1024, 1366)};
  for (final MapEntry(key: name, value: size) in sizes.entries) {
    testWidgets('no overflow on $name', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await pumpApp(tester);
      await register(tester);
      await tapAndSettle(tester, find.text('Забронювати'));

      expect(tester.takeException(), isNull);
    });
  }
}
