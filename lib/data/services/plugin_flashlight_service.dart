import 'package:laundry_flashlight/laundry_flashlight.dart';
import 'package:laundry_hub/domain/services/flashlight_service.dart';

/// Реалізація через власний плагін `laundry_flashlight` (окремий
/// Git-репозиторій). Застосунок імпортує лише Dart-API плагіна —
/// MethodChannel інкапсульований усередині плагіна.
class PluginFlashlightService implements IFlashlightService {
  const PluginFlashlightService();

  @override
  Future<bool> toggle() async {
    try {
      return await LaundryFlashlight.toggle();
    } on FlashlightException catch (e) {
      throw FlashlightUnavailableException(e.message);
    }
  }
}
