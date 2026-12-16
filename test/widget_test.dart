import 'package:flutter_test/flutter_test.dart';
import 'package:laundry_hub/app.dart';
import 'package:laundry_hub/data/repositories/mock_machine_repository.dart';
import 'package:laundry_hub/di/injection.dart';
import 'package:laundry_hub/domain/models/booking.dart';
import 'package:laundry_hub/domain/models/machine.dart';
import 'package:laundry_hub/domain/models/machine_status_update.dart';
import 'package:laundry_hub/domain/models/machines_result.dart';
import 'package:laundry_hub/domain/repositories/auth_repository.dart';
import 'package:laundry_hub/domain/repositories/booking_repository.dart';
import 'package:laundry_hub/domain/repositories/machine_repository.dart';
import 'package:laundry_hub/domain/services/connectivity_service.dart';
import 'package:laundry_hub/domain/services/flashlight_service.dart';
import 'package:laundry_hub/domain/services/machine_status_service.dart';
import 'package:material_ui/material_ui.dart';

import 'fakes.dart';

const String email = 'oleh@student.ua';
const String password = 'password123';
const String offlineText =
    'Немає інтернету. Обмежений режим: '
    'бронювання та оновлення машин недоступні.';

Future<void> pumpApp(
  WidgetTester tester, {
  InMemoryAuthRepository? auth,
  InMemoryBookingRepository? bookings,
  IMachineRepository? machines,
  FakeConnectivityService? connectivity,
  FakeMachineStatusService? machineStatus,
  FakeFlashlightService? flashlight,
}) async {
  // DI: у тестах у контейнер реєструються фейкові реалізації.
  getIt
    ..registerSingleton<IAuthRepository>(auth ?? InMemoryAuthRepository())
    ..registerSingleton<IBookingRepository>(
      bookings ?? InMemoryBookingRepository(),
    )
    ..registerSingleton<IMachineRepository>(
      machines ?? const MockMachineRepository(),
    )
    ..registerSingleton<IConnectivityService>(
      connectivity ?? FakeConnectivityService(),
    )
    ..registerSingleton<IMachineStatusService>(
      machineStatus ?? FakeMachineStatusService(),
    )
    ..registerSingleton<IFlashlightService>(
      flashlight ?? FakeFlashlightService(),
    );
  await tester.pumpWidget(const LaundryHubApp());
  await tester.pumpAndSettle();
}

/// Користувач, що вже має збережену сесію (для автологіну).
Future<InMemoryAuthRepository> loggedInAuth() async {
  final auth = InMemoryAuthRepository();
  await auth.register(
    name: 'Олег Коваленко',
    email: email,
    room: '312',
    password: password,
  );
  return auth;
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
  tearDown(getIt.reset);

  testWidgets('without session app opens login', (tester) async {
    await pumpApp(tester);
    expect(find.text('Вхід у LaundryHub'), findsOneWidget);
  });

  testWidgets('auto-login with saved session, even offline', (tester) async {
    await pumpApp(
      tester,
      auth: await loggedInAuth(),
      connectivity: FakeConnectivityService(online: false),
    );
    expect(find.text('Привіт, Олег!'), findsOneWidget);
    expect(find.text(offlineText), findsOneWidget);
  });

  testWidgets('registration validates input', (tester) async {
    await pumpApp(tester);
    await tapAndSettle(tester, find.text('Немає акаунта? Зареєструватися'));
    await enter(tester, 'reg_name', 'Олег2');
    await enter(tester, 'reg_email', 'oleh');
    await enter(tester, 'reg_password', 'short');
    await tapAndSettle(tester, find.text('Створити акаунт'));

    expect(find.text('Імʼя не може містити цифри'), findsOneWidget);
    expect(find.text('Email має містити @ і домен'), findsOneWidget);
  });

  testWidgets('register, logout with dialog, wrong and correct login', (
    tester,
  ) async {
    await pumpApp(tester);
    await register(tester);
    expect(find.text('Привіт, Олег!'), findsOneWidget);

    await tapAndSettle(tester, find.byTooltip('Профіль'));
    await tapAndSettle(tester, find.text('Вийти'));
    expect(find.text('Вийти з акаунта?'), findsOneWidget);
    await tapAndSettle(tester, find.widgetWithText(FilledButton, 'Вийти'));

    await login(tester, 'wrongpass1');
    expect(find.text('Невірний email або пароль'), findsOneWidget);
    await login(tester, password);
    expect(find.text('Привіт, Олег!'), findsOneWidget);
  });

  testWidgets('login is blocked without internet', (tester) async {
    final auth = await loggedInAuth();
    await auth.logout();
    await pumpApp(
      tester,
      auth: auth,
      connectivity: FakeConnectivityService(online: false),
    );
    await login(tester, password);

    expect(find.textContaining('Немає інтернету'), findsOneWidget);
    expect(find.text('Привіт, Олег!'), findsNothing);
  });

  testWidgets('offline banner reacts in real time', (tester) async {
    final connectivity = FakeConnectivityService();
    await pumpApp(
      tester,
      auth: await loggedInAuth(),
      connectivity: connectivity,
    );
    expect(find.text(offlineText), findsNothing);

    connectivity.setOnline(false);
    await tester.pumpAndSettle();
    expect(find.text(offlineText), findsOneWidget);

    await tapAndSettle(tester, find.text('Забронювати'));
    expect(find.text('Нове бронювання'), findsNothing);

    connectivity.setOnline(true);
    await tester.pumpAndSettle();
    expect(find.text(offlineText), findsNothing);
  });

  testWidgets('MQTT update changes machine status on screen', (tester) async {
    final mqtt = FakeMachineStatusService();
    await pumpApp(tester, auth: await loggedInAuth(), machineStatus: mqtt);
    expect(find.text('Датчики онлайн'), findsOneWidget);

    mqtt.emit(
      const MachineStatusUpdate(
        machineId: 'm1',
        status: MachineStatus.busy,
        minutesLeft: 37,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Залишилось 37 хв'), findsOneWidget);
  });

  testWidgets('booking can be deleted', (tester) async {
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
    await pumpApp(tester, auth: await loggedInAuth(), bookings: bookings);

    await tapAndSettle(tester, find.byKey(const Key('delete_b1')));
    await tapAndSettle(tester, find.text('Так, скасувати'));
    expect(find.byKey(const Key('delete_b1')), findsNothing);
  });

  testWidgets('server error shows message and retry works', (tester) async {
    final machines = FakeMachineRepository(
      error: const DataException('Немає зʼєднання з сервером'),
    );
    await pumpApp(tester, auth: await loggedInAuth(), machines: machines);
    expect(find.text('Немає зʼєднання з сервером'), findsOneWidget);

    machines
      ..error = null
      ..result = await const MockMachineRepository().getAll();
    await tapAndSettle(tester, find.text('Спробувати ще'));
    expect(find.text('Пралка №1'), findsOneWidget);
    expect(machines.calls, 2);
  });

  testWidgets('offline shows cached data instead of error', (tester) async {
    final online = await const MockMachineRepository().getAll();
    final machines = FakeMachineRepository(
      result: MachinesResult(
        online.machines,
        cachedAt: DateTime(2026, 12, 9, 10, 30),
      ),
    );
    await pumpApp(tester, auth: await loggedInAuth(), machines: machines);

    expect(find.text('Сервер недоступний'), findsOneWidget);
    expect(find.text('Пралка №1'), findsOneWidget);
  });

  testWidgets('easter egg: long press on avatar toggles flashlight', (
    tester,
  ) async {
    await pumpApp(tester, auth: await loggedInAuth());
    await tapAndSettle(tester, find.byTooltip('Профіль'));

    await tester.longPress(find.byKey(const Key('profile_avatar')));
    await tester.pumpAndSettle();
    expect(find.text('Ліхтарик увімкнено 🔦'), findsOneWidget);
  });

  testWidgets('unsupported platform shows dialog instead of crash', (
    tester,
  ) async {
    await pumpApp(
      tester,
      auth: await loggedInAuth(),
      flashlight: FakeFlashlightService(available: false),
    );
    await tapAndSettle(tester, find.byTooltip('Профіль'));

    await tester.longPress(find.byKey(const Key('profile_avatar')));
    await tester.pumpAndSettle();
    expect(find.text('Ліхтарик недоступний'), findsOneWidget);
    expect(find.text('Ліхтарик підтримується лише на Android'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  const sizes = {'phone': Size(375, 667), 'tablet': Size(1024, 1366)};
  for (final MapEntry(key: name, value: size) in sizes.entries) {
    testWidgets('no overflow on $name', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await pumpApp(
        tester,
        auth: await loggedInAuth(),
        connectivity: FakeConnectivityService(online: false),
      );
      expect(tester.takeException(), isNull);
    });
  }
}
