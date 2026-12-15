import 'package:laundry_hub/domain/models/machine.dart';

/// Результат завантаження списку машин.
///
/// Якщо [cachedAt] не `null` — сервер був недоступний і показано
/// збережені раніше (офлайн) дані.
class MachinesResult {
  const MachinesResult(this.machines, {this.cachedAt});

  final List<Machine> machines;
  final DateTime? cachedAt;

  bool get isFromCache => cachedAt != null;
}
