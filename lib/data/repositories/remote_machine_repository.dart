import 'package:laundry_hub/data/api/api_client.dart';
import 'package:laundry_hub/data/api/api_config.dart';
import 'package:laundry_hub/data/api/api_exception.dart';
import 'package:laundry_hub/data/api/machine_dto.dart';
import 'package:laundry_hub/domain/models/machines_result.dart';
import 'package:laundry_hub/domain/repositories/machine_repository.dart';

/// Мережева реалізація [IMachineRepository]: GET /machines (MockAPI).
class RemoteMachineRepository implements IMachineRepository {
  RemoteMachineRepository(this._api);

  final ApiClient _api;

  @override
  Future<MachinesResult> getAll() async {
    final json = await _api.getJson(ApiConfig.machinesPath);
    if (json is! List<dynamic>) {
      throw const ApiException('Сервер повернув некоректні дані');
    }

    try {
      final machines = [
        for (final item in json)
          MachineDto.fromJson(item as Map<String, dynamic>).toDomain(),
      ];
      return MachinesResult(machines);
    } on Object {
      // FormatException або TypeError (неправильний тип поля).
      throw const ApiException('Сервер повернув некоректні дані');
    }
  }
}
