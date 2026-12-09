import 'package:laundry_hub/domain/models/machine.dart';

/// Контракт отримання списку пральних машин.
abstract interface class IMachineRepository {
  Future<List<Machine>> getAll();
}
