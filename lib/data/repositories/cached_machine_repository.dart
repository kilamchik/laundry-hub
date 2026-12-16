import 'package:laundry_hub/data/cache/machine_cache.dart';
import 'package:laundry_hub/domain/models/machines_result.dart';
import 'package:laundry_hub/domain/repositories/machine_repository.dart';

/// Offline-First обгортка (патерн Decorator) над будь-яким
/// [IMachineRepository]:
///
/// 1. пробує отримати дані з мережі;
/// 2. при успіху — зберігає їх у кеш і повертає;
/// 3. при помилці — повертає останні збережені дані;
/// 4. лише якщо кешу немає — пробрасує помилку в UI.
class CachedMachineRepository implements IMachineRepository {
  CachedMachineRepository({
    required IMachineRepository remote,
    required IMachineCache cache,
  }) : _source = remote,
       _localCache = cache;

  final IMachineRepository _source;
  final IMachineCache _localCache;

  @override
  Future<MachinesResult> getAll() async {
    try {
      final fresh = await _source.getAll();
      await _localCache.save(fresh);
      return fresh;
    } on DataException {
      final cached = await _localCache.load();
      if (cached != null) return cached;
      rethrow;
    }
  }
}
