import 'dart:async';
import 'package:elx_device/features/dashboard/presentation/state/devices_providers.dart';
import 'package:elx_device/features/dashboard/presentation/state/room_providers.dart';
import 'package:elx_device/features/dashboard/presentation/state/screen_context.dart';
import 'package:elx_device/features/dashboard/presentation/widgets/devices_grid.dart';
import 'package:elx_device/features/dashboard/presentation/widgets/home_scaffold.dart';
import 'package:elx_device/features/dashboard/presentation/widgets/rooms_carousel.dart';
import 'package:elx_device/features/mqtt/mqtt_cmd_worker_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mqtt_client/mqtt_client.dart';
import '../../../core/network/mqtt/mqtt_service.dart';
import '../../mqtt/mqtt_providers.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cfg = ref.watch(topBarConfigProvider);

    ref.watch(mqttRepoProvider);
    ref.watch(mqttCmdWorkerProvider);

    final devicesAsync = (cfg.mode == ScreenMode.room)
        ? ref.watch(devicesByRoomIdProvider(ref.watch(currentRoomIdProvider)))
        : ref.watch(devicesAllProvider);

    return HomeScaffold(
      body: Expanded(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: const SizedBox(height: 24)),
            const SliverToBoxAdapter(child: MqttDebugPanel()), // <-- вот она
            SliverToBoxAdapter(child: const SizedBox(height: 24)),
            if (cfg.showRoomsCarousel) SliverToBoxAdapter(child: RoomsCarousel()),
            if (cfg.showRoomsCarousel) const SliverToBoxAdapter(child: SizedBox(height: 16)),
            if (cfg.mode != ScreenMode.device) ...DevicesGridSection.sliversFrom(devicesAsync),
          ],
        ),
      ),
    );
  }
}

class MqttDebugPanel extends ConsumerStatefulWidget {
  const MqttDebugPanel({super.key});
  @override
  ConsumerState<MqttDebugPanel> createState() => _MqttDebugPanelState();
}

class _MqttDebugPanelState extends ConsumerState<MqttDebugPanel> {
  StreamSubscription<MqttConnectionState>? _connSub;
  StreamSubscription<MqttUpdate>? _updSub;

  MqttConnectionState _state = MqttConnectionState.disconnected;
  final _last = <MqttUpdate>[];

  @override
  void initState() {
    super.initState();
    // когда сервис готов — подпишемся на его стримы
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final svcAsync = ref.read(mqttServiceProvider);
      svcAsync.whenData((svc) {
        _connSub?.cancel();
        _updSub?.cancel();

        _connSub = svc.connectionStates.listen((s) {
          setState(() => _state = s);
        });
        _updSub = svc.updates.listen((u) {
          setState(() {
            _last.insert(0, u);
            if (_last.length > 5) _last.removeLast();
          });
        });
      });
    });
  }

  @override
  void dispose() {
    _connSub?.cancel();
    _updSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final repoAsync = ref.watch(mqttRepoProvider);

    final statusText = switch (_state) {
      MqttConnectionState.connected => 'Connected',
      MqttConnectionState.connecting => 'Connecting…',
      _ => 'Disconnected',
    };

    final errorWidget = repoAsync.when(
      data: (_) => const SizedBox.shrink(),
      loading: () => const SizedBox.shrink(),
      error: (e, st) => Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Text(
          'MQTT error: $e',
          style: const TextStyle(color: Colors.red),
        ),
      ),
    );

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // строка статуса + кнопка
            Row(
              children: [
                Text('MQTT: $statusText',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: _state == MqttConnectionState.connected
                          ? Colors.green
                          : (_state == MqttConnectionState.connecting
                          ? Colors.orange
                          : Colors.red),
                    )),
                const Spacer(),
                repoAsync.when(
                  data: (repo) => TextButton(
                    onPressed: () async => repo.start(), // мягкий reconnect/subscribe
                    child: const Text('Reconnect'),
                  ),
                  loading: () => const Text('Starting…'),
                  error: (e, _) => TextButton(
                    onPressed: () {
                      ref.invalidate(mqttServiceProvider);
                      ref.invalidate(mqttRepoProvider);
                    },
                    child: const Text('Retry'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            errorWidget,
            // последние сообщения
            if (_last.isEmpty)
              const Text('No messages yet')
            else
              ..._last.map((u) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Text(
                  '≤ ${u.topic}: ${u.payloadAsString.length > 120 ? u.payloadAsString.substring(0, 120) + "…" : u.payloadAsString}',
                  style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
                ),
              )),
          ],
        ),
      ),
    );
  }
}