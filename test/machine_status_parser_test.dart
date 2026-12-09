import 'package:flutter_test/flutter_test.dart';
import 'package:laundry_hub/data/services/machine_status_parser.dart';
import 'package:laundry_hub/domain/models/machine.dart';

void main() {
  const topic = 'laundryhub/kilamchik/machines/m2/status';

  test('parses valid JSON payload', () {
    final update = parseMachineStatus(
      topic,
      '{"status": "busy", "minutesLeft": 25}',
    );
    expect(update?.machineId, 'm2');
    expect(update?.status, MachineStatus.busy);
    expect(update?.minutesLeft, 25);
  });

  test('supports free and out_of_order', () {
    expect(
      parseMachineStatus(topic, '{"status": "free"}')?.status,
      MachineStatus.free,
    );
    expect(
      parseMachineStatus(topic, '{"status": "out_of_order"}')?.status,
      MachineStatus.outOfOrder,
    );
  });

  test('ignores invalid topic or payload', () {
    expect(parseMachineStatus('other/topic', '{"status": "free"}'), isNull);
    expect(parseMachineStatus(topic, 'not json'), isNull);
    expect(parseMachineStatus(topic, '{"status": "flying"}'), isNull);
    expect(parseMachineStatus(topic, '[1, 2, 3]'), isNull);
  });
}
