import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../ui/home_theme.dart';
import '../state/devices_providers.dart';
import '../state/room_providers.dart';
import '../../data/models/device_obx.dart';
import '../../data/models/room_obx.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../state/devices_providers.dart';
import '../state/obx_providers.dart';
import '../state/room_providers.dart';
import '../ui/home_theme.dart';

class AcDeviceBody extends ConsumerStatefulWidget {
  const AcDeviceBody({super.key});

  @override
  ConsumerState<AcDeviceBody> createState() => _AcDeviceBodyState();
}

class _AcDeviceBodyState extends ConsumerState<AcDeviceBody> {
  int? _dragTemp;

  static const int _minTemp = 16;
  static const int _maxTemp = 30;

  int? _lastWrittenTemp;

  @override
  Widget build(BuildContext context) {
    final deviceId = ref.watch(currentDeviceIdProvider);
    if (deviceId == null) {
      return const SizedBox.shrink();
    }

    final devAsync = ref.watch(deviceByIdProvider(deviceId));
    return devAsync.when(
      loading: () => const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => Padding(
        padding: const EdgeInsets.all(24),
        child: Text('Ошибка загрузки устройства: $e', style: const TextStyle(color: Colors.red)),
      ),
      data: (d) {
        if (d == null) {
          return const Padding(
            padding: EdgeInsets.all(24),
            child: Text('Устройство не найдено', style: TextStyle(color: Colors.white70)),
          );
        }

        final rid = d.room.targetId;
        final roomAsync = (rid != null && rid > 0) ? ref.watch(roomByIdProvider(rid)) : const AsyncValue<RoomObx?>.data(null);

        final repo = ref.read(devicesRepoProvider);

        final currentTemp = (_dragTemp ?? d.tempSetpoint ?? 20).clamp(_minTemp, _maxTemp);

        return ListView(
          padding: EdgeInsets.only(top: 24),
          children: [
            roomAsync.when(
              data: (room) => _MetricsRowLarge(
                temperature: room?.temperatureC,
                humidity: room?.humidityPct,
                consumptionKw: _formatConsumptionKw(d.consumption),
              ),
              loading: () => const SizedBox(),
              error: (_, __) => _MetricsRowLarge(
                temperature: null, humidity: null, consumptionKw: _formatConsumptionKw(d.consumption),
              ),
            ),
          ],
        );
      }
    );
  }

  String _formatConsumptionKw(int? value) {
    if (value == null) return '—';
    return '${value}kw';
  }
}

class _MetricsRowLarge extends StatelessWidget {
  const _MetricsRowLarge({this.temperature, this.humidity, required this.consumptionKw});
  final int? temperature;
  final int? humidity;
  final String consumptionKw;

  static const double kPrimarySize = 30;
  static const double kUnitSize = 15;

  TextStyle get _label => TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 12, fontWeight: FontWeight.w400);
  TextStyle get _primary => const TextStyle(color: Colors.white, fontSize: kPrimarySize, fontWeight: FontWeight.w400);
  TextStyle get _unit    => const TextStyle(color: Colors.white, fontSize: kUnitSize,   fontWeight: FontWeight.w400);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          _cell(
            label: 'Температура',
            value: RichText(
              text: TextSpan(
                children: [
                  TextSpan(text: temperature != null ? '${temperature}' : '—', style: _primary),
                  if (temperature != null) const TextSpan(text: ' '),
                  if (temperature != null) TextSpan(text: '℃', style: _unit),
                ],
              ),
              textAlign: TextAlign.center,
              textHeightBehavior: const TextHeightBehavior(applyHeightToFirstAscent: false, applyHeightToLastDescent: false),
            ),
          ),
          _cell(
            label: 'Влажность',
            value: RichText(
              text: TextSpan(
                children: [
                  TextSpan(text: humidity != null ? '$humidity' : '—', style: _primary),
                  if (humidity != null) const TextSpan(text: ' '),
                  if (humidity != null) TextSpan(text: '%', style: _unit),
                ],
              ),
              textAlign: TextAlign.center,
              textHeightBehavior: const TextHeightBehavior(applyHeightToFirstAscent: false, applyHeightToLastDescent: false),
            ),
          ),
          _cell(
            label: 'Потребление',
            value: RichText(
              text: TextSpan(
                children: [
                  WidgetSpan(
                    alignment: PlaceholderAlignment.baseline,
                    baseline: TextBaseline.alphabetic,
                    child: SvgPicture.asset(
                      'assets/icons/electricity_icon.svg',
                      width: 30, height: 30,
                      colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
                    ),
                  ),
                  const TextSpan(text: '  '),
                  TextSpan(text: consumptionKw, style: _unit),
                ],
              ),
              textAlign: TextAlign.center,
              textHeightBehavior: const TextHeightBehavior(applyHeightToFirstAscent: false, applyHeightToLastDescent: false),
            ),
          ),
        ],
      ),
    );
  }

  Widget _cell({required String label, required Widget value}) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: HomeDims.hPad),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(label, style: _label, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            value,
          ],
        ),
      ),
    );
  }
}