import 'package:get_it/get_it.dart';
import 'package:laundry_hub/data/api/api_client.dart';
import 'package:laundry_hub/data/api/api_config.dart';
import 'package:laundry_hub/data/cache/machine_cache.dart';
import 'package:laundry_hub/data/repositories/cached_machine_repository.dart';
import 'package:laundry_hub/data/repositories/prefs_auth_repository.dart';
import 'package:laundry_hub/data/repositories/prefs_booking_repository.dart';
import 'package:laundry_hub/data/repositories/remote_machine_repository.dart';
import 'package:laundry_hub/data/services/connectivity_plus_service.dart';
import 'package:laundry_hub/data/services/mqtt_machine_status_service.dart';
import 'package:laundry_hub/data/services/plugin_flashlight_service.dart';
import 'package:laundry_hub/data/storage/secure_session_storage.dart';
import 'package:laundry_hub/domain/repositories/auth_repository.dart';
import 'package:laundry_hub/domain/repositories/booking_repository.dart';
import 'package:laundry_hub/domain/repositories/machine_repository.dart';
import 'package:laundry_hub/domain/services/connectivity_service.dart';
import 'package:laundry_hub/domain/services/flashlight_service.dart';
import 'package:laundry_hub/domain/services/machine_status_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Єдиний DI-контейнер (Service Locator) застосунку.
final GetIt getIt = GetIt.instance;

/// Реєструє всі сервіси та репозиторії як Singleton.
///
/// `registerLazySingleton` створює обʼєкт один раз — при першому
/// зверненні — і далі завжди повертає той самий екземпляр.
/// Реєстрація йде за абстракцією (I…), тож решта коду не знає
/// про конкретні класи.
void configureDependencies() {
  getIt
    ..registerLazySingleton<SharedPreferencesAsync>(SharedPreferencesAsync.new)
    ..registerLazySingleton<ApiClient>(
      () => ApiClient(baseUrl: ApiConfig.baseUrl),
    )
    ..registerLazySingleton<IAuthRepository>(
      () => PrefsAuthRepository(getIt(), SecureSessionStorage()),
    )
    ..registerLazySingleton<IBookingRepository>(
      () => PrefsBookingRepository(getIt()),
    )
    ..registerLazySingleton<IMachineRepository>(
      () => CachedMachineRepository(
        remote: RemoteMachineRepository(getIt()),
        cache: PrefsMachineCache(getIt()),
      ),
    )
    ..registerLazySingleton<IConnectivityService>(ConnectivityPlusService.new)
    ..registerLazySingleton<IMachineStatusService>(MqttMachineStatusService.new)
    ..registerLazySingleton<IFlashlightService>(PluginFlashlightService.new);
}
