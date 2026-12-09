import 'dart:async';
import 'dart:developer';

import 'package:laundry_hub/data/services/machine_status_parser.dart';
import 'package:laundry_hub/domain/models/machine_status_update.dart';
import 'package:laundry_hub/domain/services/machine_status_service.dart';
import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';

/// Реалізація [IMachineStatusService] через MQTT (mqtt_client).
///
/// Підписується на [MqttConfig.statusTopic], декодує payload і віддає
/// результат у broadcast-потоки, на які підписується UI-контролер.
class MqttMachineStatusService implements IMachineStatusService {
  final StreamController<MachineStatusUpdate> _updates =
      StreamController<MachineStatusUpdate>.broadcast();
  final StreamController<RealtimeStatus> _status =
      StreamController<RealtimeStatus>.broadcast();

  MqttServerClient? _client;
  StreamSubscription<List<MqttReceivedMessage<MqttMessage>>>? _messages;

  @override
  Stream<MachineStatusUpdate> get updates => _updates.stream;

  @override
  Stream<RealtimeStatus> get status => _status.stream;

  @override
  Future<void> connect() async {
    if (_client != null) return;

    // У MQTT 3.1 clientId — максимум 23 символи, тому робимо короткий.
    final clientId = 'lh_${DateTime.now().millisecondsSinceEpoch % 100000000}';
    final client = MqttServerClient.withPort(
      MqttConfig.host,
      clientId,
      MqttConfig.port,
    );
    client
      ..logging(on: false)
      ..setProtocolV311()
      ..keepAlivePeriod = 20
      ..autoReconnect = true
      ..onConnected = (() => _status.add(RealtimeStatus.connected))
      ..onDisconnected = (() => _status.add(RealtimeStatus.disconnected))
      ..onAutoReconnect = (() => _status.add(RealtimeStatus.connecting))
      ..onAutoReconnected = (() => _status.add(RealtimeStatus.connected))
      ..connectionMessage = MqttConnectMessage()
          .withClientIdentifier(clientId)
          .startClean();

    _client = client;
    _status.add(RealtimeStatus.connecting);
    try {
      await client.connect().timeout(const Duration(seconds: 10));
    } catch (error) {
      log('Не вдалося підключитися до брокера', name: 'mqtt', error: error);
      _reset();
      return;
    }
    final state = client.connectionStatus?.state;
    if (state != MqttConnectionState.connected) {
      log('Брокер відхилив підключення: $state', name: 'mqtt');
      _reset();
      return;
    }

    client.subscribe(MqttConfig.statusTopic, MqttQos.atLeastOnce);
    _messages = client.updates?.listen(_onMessages);
  }

  @override
  void disconnect() => _reset();

  void _onMessages(List<MqttReceivedMessage<MqttMessage>> messages) {
    for (final message in messages) {
      final publish = message.payload;
      if (publish is! MqttPublishMessage) continue;

      final payload = MqttPublishPayload.bytesToStringAsString(
        publish.payload.message,
      );
      final update = parseMachineStatus(message.topic, payload);
      if (update != null) _updates.add(update);
    }
  }

  void _reset() {
    _messages?.cancel();
    _messages = null;
    _client?.disconnect();
    _client = null;
    _status.add(RealtimeStatus.disconnected);
  }
}
