import 'package:laundry_hub/domain/models/machine.dart';
import 'package:laundry_hub/domain/models/machines_result.dart';
import 'package:laundry_hub/domain/repositories/machine_repository.dart';

/// Статичний список машин (Лаб. №3). Залишений для тестів і як приклад
/// поліморфізму: у main.dart замінений на мережеву реалізацію.
class MockMachineRepository implements IMachineRepository {
  const MockMachineRepository();

  static const List<Machine> _machines = [
    Machine(id: 'm1', name: 'Пралка №1', floor: 1, status: MachineStatus.free),
    Machine(
      id: 'm2',
      name: 'Пралка №2',
      floor: 1,
      status: MachineStatus.busy,
      minutesLeft: 25,
    ),
    Machine(id: 'm3', name: 'Пралка №3', floor: 2, status: MachineStatus.free),
    Machine(
      id: 'm4',
      name: 'Пралка №4',
      floor: 2,
      status: MachineStatus.busy,
      minutesLeft: 48,
    ),
    Machine(
      id: 'm5',
      name: 'Пралка №5',
      floor: 3,
      status: MachineStatus.outOfOrder,
    ),
    Machine(id: 'm6', name: 'Пралка №6', floor: 3, status: MachineStatus.free),
  ];

  @override
  Future<MachinesResult> getAll() async => const MachinesResult(_machines);
}
