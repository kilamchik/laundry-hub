import 'package:laundry_hub/domain/models/machine.dart';
import 'package:laundry_hub/domain/repositories/machine_repository.dart';

/// Статичний список машин. У Лаб. №5 буде замінено на REST API
/// без змін в UI — достатньо іншої реалізації [IMachineRepository].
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
  Future<List<Machine>> getAll() async => _machines;
}
