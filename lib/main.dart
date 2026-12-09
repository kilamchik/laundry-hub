import 'package:laundry_hub/app.dart';
import 'package:laundry_hub/data/repositories/mock_machine_repository.dart';
import 'package:laundry_hub/data/repositories/prefs_auth_repository.dart';
import 'package:laundry_hub/data/repositories/prefs_booking_repository.dart';
import 'package:laundry_hub/data/services/connectivity_plus_service.dart';
import 'package:laundry_hub/data/services/mqtt_machine_status_service.dart';
import 'package:laundry_hub/data/storage/secure_session_storage.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Точка збирання залежностей: лише тут UI «знайомиться»
/// з конкретними реалізаціями (SharedPreferences, SecureStorage, MQTT).
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = SharedPreferencesAsync();

  runApp(
    LaundryHubApp(
      authRepository: PrefsAuthRepository(prefs, SecureSessionStorage()),
      bookingRepository: PrefsBookingRepository(prefs),
      machineRepository: const MockMachineRepository(),
      connectivity: ConnectivityPlusService(),
      machineStatus: MqttMachineStatusService(),
    ),
  );
}
