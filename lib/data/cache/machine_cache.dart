import 'dart:convert';

import 'package:laundry_hub/data/api/machine_dto.dart';
import 'package:laundry_hub/domain/models/machines_result.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Локальний кеш останнього успішного списку машин.
abstract interface class IMachineCache {
  Future<void> save(MachinesResult result);

  /// Збережені дані (з часом збереження) або `null`, якщо кешу немає.
  Future<MachinesResult?> load();
}

/// Кеш у SharedPreferences: JSON-список машин + час збереження.
class PrefsMachineCache implements IMachineCache {
  PrefsMachineCache(this._prefs);

  static const String _key = 'machines_cache';

  final SharedPreferencesAsync _prefs;

  @override
  Future<void> save(MachinesResult result) {
    final json = {
      'savedAt': DateTime.now().toIso8601String(),
      'machines': [
        for (final machine in result.machines)
          MachineDto.fromDomain(machine).toJson(),
      ],
    };
    return _prefs.setString(_key, jsonEncode(json));
  }

  @override
  Future<MachinesResult?> load() async {
    final raw = await _prefs.getString(_key);
    if (raw == null) return null;
    try {
      final json = jsonDecode(raw) as Map<String, dynamic>;
      final items = json['machines'] as List<dynamic>;
      return MachinesResult([
        for (final item in items)
          MachineDto.fromJson(item as Map<String, dynamic>).toDomain(),
      ], cachedAt: DateTime.parse(json['savedAt'] as String));
    } on Object {
      return null; // пошкоджений кеш — ніби його немає
    }
  }
}
