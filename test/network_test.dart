import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:laundry_hub/data/api/api_client.dart';
import 'package:laundry_hub/data/api/api_exception.dart';
import 'package:laundry_hub/data/repositories/cached_machine_repository.dart';
import 'package:laundry_hub/data/repositories/remote_machine_repository.dart';
import 'package:laundry_hub/domain/models/machine.dart';
import 'package:laundry_hub/domain/models/machines_result.dart';
import 'package:laundry_hub/domain/repositories/machine_repository.dart';

import 'fakes.dart';

const String machinesJson = '''
[
  {"id": "1", "code": "m1", "name": "Пралка №1", "floor": 1,
   "status": "busy", "minutesLeft": 25},
  {"id": "2", "code": "m2", "name": "Пралка №2", "floor": 2,
   "status": "out_of_order", "minutesLeft": 0}
]
''';

ApiClient clientReturning(int status, String body) {
  return ApiClient(
    baseUrl: 'https://test.api',
    client: MockClient(
      (_) async => http.Response.bytes(utf8.encode(body), status),
    ),
  );
}

void main() {
  group('RemoteMachineRepository', () {
    test('parses JSON from server into domain models', () async {
      final repo = RemoteMachineRepository(clientReturning(200, machinesJson));
      final result = await repo.getAll();

      expect(result.machines, hasLength(2));
      expect(result.machines.first.id, 'm1');
      expect(result.machines.first.name, 'Пралка №1');
      expect(result.machines.first.status, MachineStatus.busy);
      expect(result.machines.last.status, MachineStatus.outOfOrder);
      expect(result.isFromCache, isFalse);
    });

    test('non-2xx status becomes readable ApiException', () async {
      final repo = RemoteMachineRepository(clientReturning(404, 'Not found'));
      await expectLater(
        repo.getAll(),
        throwsA(
          isA<ApiException>()
              .having((e) => e.statusCode, 'statusCode', 404)
              .having((e) => e.message, 'message', isNotEmpty),
        ),
      );
    });

    test('invalid JSON does not crash the app', () async {
      final repo = RemoteMachineRepository(clientReturning(200, '<html>'));
      await expectLater(repo.getAll(), throwsA(isA<ApiException>()));
    });

    test('network failure becomes ApiException', () async {
      final repo = RemoteMachineRepository(
        ApiClient(
          baseUrl: 'https://test.api',
          client: MockClient((_) async => throw http.ClientException('x')),
        ),
      );
      await expectLater(repo.getAll(), throwsA(isA<ApiException>()));
    });
  });

  group('CachedMachineRepository (Offline-First)', () {
    const machine = Machine(
      id: 'm1',
      name: 'Пралка №1',
      floor: 1,
      status: MachineStatus.free,
    );

    test('saves fresh data and returns cache when offline', () async {
      final remote = FakeMachineRepository(
        result: const MachinesResult([machine]),
      );
      final cache = InMemoryMachineCache();
      final repo = CachedMachineRepository(remote: remote, cache: cache);

      final online = await repo.getAll();
      expect(online.isFromCache, isFalse);

      remote.error = const ApiException('Немає зʼєднання з сервером');
      final offline = await repo.getAll();
      expect(offline.isFromCache, isTrue);
      expect(offline.machines.single.id, 'm1');
    });

    test('rethrows error when there is no cache', () async {
      final repo = CachedMachineRepository(
        remote: FakeMachineRepository(error: const DataException('offline')),
        cache: InMemoryMachineCache(),
      );
      await expectLater(repo.getAll(), throwsA(isA<DataException>()));
    });
  });
}
