import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../ui/home_theme.dart';
import '../state/devices_providers.dart';
import '../state/room_providers.dart';
import '../../data/models/room_obx.dart';
import '../state/obx_providers.dart';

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
  DateTime _lastWriteTs = DateTime.fromMillisecondsSinceEpoch(0);
  static const _writeGap = Duration(milliseconds: 90);
  int? _pendingTemp;
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _maybeWriteTemp(DevicesRepo repo, int deviceId, int t) {
    if (_lastWrittenTemp == t) return;

    final now = DateTime.now();
    final since = now.difference(_lastWriteTs);

    if (since >= _writeGap) {
      repo.updatePartial(deviceId, (x) => x.tempSetpoint = t);
      _lastWrittenTemp = t;
      _lastWriteTs = now;
      return;
    }

    _pendingTemp = t;
    _debounce ??= Timer(_writeGap - since, () {
      final val = _pendingTemp;
      _debounce = null;
      if (val != null && val != _lastWrittenTemp) {
        repo.updatePartial(deviceId, (x) => x.tempSetpoint = val);
        _lastWrittenTemp = val;
        _lastWriteTs = DateTime.now();
        _pendingTemp = null;
      }
    });
  }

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

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 24),
            roomAsync.when(
              data: (room) => _MetricsRowLarge(
                temperature: room?.temperatureC,
                humidity: room?.humidityPct,
                consumptionKw: _formatConsumptionKw(d.consumption),
              ),
              loading: () => const SizedBox(),
              error: (_, __) => _MetricsRowLarge(
                temperature: null,
                humidity: null,
                consumptionKw: _formatConsumptionKw(d.consumption),
              ),
            ),
            const SizedBox(height: 16),
            _TemperatureDial(
              value: currentTemp,
              min: _minTemp,
              max: _maxTemp,
              size: AcDims.dialSize,
              rotationDeg: AcDims.dialRotationDeg,
              startDeg: AcDims.dialStartDeg,
              sweepDeg: AcDims.dialSweepDeg,
              strokeWidth: AcDims.dialStroke,
              knobRadius: AcDims.dialKnobR,
              onChanging: (t) { setState(() => _dragTemp = t); _maybeWriteTemp(repo, d.id, t); },
              onChanged: (t) { _maybeWriteTemp(repo, d.id, t.clamp(_minTemp, _maxTemp)); setState(() => _dragTemp = null); },
              onPower: () async {
                await repo.toggle(d.id, !d.enabled);
                HapticFeedback.selectionClick();
              },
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
                  TextSpan(text: temperature != null ? '$temperature' : '—', style: _primary),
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

class _TemperatureDial extends StatefulWidget {
  const _TemperatureDial({
    required this.value,
    required this.min,
    required this.max,
    required this.onChanging,
    required this.onChanged,
    this.size = 248,
    this.rotationDeg = 0,
    this.startDeg = 135,
    this.sweepDeg = 270,
    this.strokeWidth = 18,
    this.knobRadius = 12,
    this.onPower,
  });

  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanging;
  final ValueChanged<int> onChanged;

  final VoidCallback? onPower;

  final double size;
  final double rotationDeg;
  final double startDeg;
  final double sweepDeg;
  final double strokeWidth;
  final double knobRadius;

  @override
  State<_TemperatureDial> createState() => _TemperatureDialState();
}

class _TemperatureDialState extends State<_TemperatureDial> {
  late double _current;
  late double _startRad;
  late double _sweepRad;

  bool _dragging = false;

  Offset _center(double size) => Offset(size / 2, size / 2);
  double _radius(double size) => math.min(size, size) / 2 - widget.strokeWidth / 2 - widget.knobRadius / 2;

  Offset _knobPos(double size) {
    final t = ((_current - widget.min) / (widget.max - widget.min)).clamp(0.0, 1.0);
    final ang = _startRad + _sweepRad * t;
    final c = _center(size);
    final r = _radius(size);
    return Offset(c.dx + r * math.cos(ang), c.dy + r * math.sin(ang));
  }

  double get _grabRadius => widget.knobRadius + 10;

  @override
  void initState() {
    super.initState();
    _current = widget.value.toDouble();
    _startRad = _deg2rad(widget.startDeg);
    _sweepRad = _deg2rad(widget.sweepDeg);
  }

  @override
  void didUpdateWidget(covariant _TemperatureDial oldWidget) {
    super.didUpdateWidget(oldWidget);
    _current = widget.value.toDouble();
    if (oldWidget.startDeg != widget.startDeg || oldWidget.sweepDeg != widget.sweepDeg) {
      _startRad = _deg2rad(widget.startDeg);
      _sweepRad = _deg2rad(widget.sweepDeg);
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = widget.size;

    return RepaintBoundary(
      child: Transform.rotate(
        angle: _deg2rad(widget.rotationDeg),
        child: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onPanStart: (d) {
            final sizePx = widget.size;
            final p = d.localPosition;
            final kp = _knobPos(sizePx);
            if ((p - kp).distance <= _grabRadius) {
              _dragging = true;
              _updateFromLocalPos(p, sizePx, commit: false);
            } else {
              _dragging = false;
            }
          },
          onPanUpdate: (d) {
            if (!_dragging) return;
            _updateFromLocalPos(d.localPosition, widget.size, commit: false);
          },
          onPanEnd: (_) {
            if (_dragging) widget.onChanged(_current.round());
            _dragging = false;
          },
          onTapDown: (d) {
            final p = d.localPosition;
            final kp = _knobPos(widget.size);
            if ((p - kp).distance <= _grabRadius) {
              _dragging = true;
              _updateFromLocalPos(p, widget.size, commit: true);
              _dragging = false;
            }
          },
          child: SizedBox(
            width: size, height: size,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CustomPaint(
                  painter: _DialPainter(
                    value: _current,
                    min: widget.min.toDouble(),
                    max: widget.max.toDouble(),
                    startAngle: _startRad,
                    sweepAngle: _sweepRad,
                    strokeWidth: widget.strokeWidth,
                    knobRadius: widget.knobRadius,
                  ),
                  size: Size(size, size),
                ),

                _DialOverlay(
                  size: size,
                  current: _current.round(),
                  min: widget.min,
                  max: widget.max,
                  onMinus: () {
                    final v = (_current - 1).clamp(widget.min.toDouble(), widget.max.toDouble()).round();
                    setState(() => _current = v.toDouble());
                    widget.onChanging(v);
                    widget.onChanged(v);
                  },
                  onPlus: () {
                    final v = (_current + 1).clamp(widget.min.toDouble(), widget.max.toDouble()).round();
                    setState(() => _current = v.toDouble());
                    widget.onChanging(v);
                    widget.onChanged(v);
                  },
                  onPower: widget.onPower ?? () {},
                  modeLabel: 'Авто',
                  header: 'Температура ${_current.round()}℃',
                  minLabel: '${widget.min}°C',
                  maxLabel: '${widget.max}°C',
                ),
              ],
            )
          ),
        ),
      ),
    );
  }

  void _updateFromLocalPos(Offset p, double size, {required bool commit}) {
    final center = Offset(size / 2, size / 2);
    final v = p - center;

    double angle = math.atan2(v.dy, v.dx);
    if (angle < 0) angle += 2 * math.pi;

    final start = _normalizeAngle(_startRad);
    final endRaw = _normalizeAngle(_startRad + _sweepRad);

    double sector = endRaw - start;
    if (sector <= 0) sector += 2 * math.pi;

    double dist = angle - start;
    if (dist < 0) dist += 2 * math.pi;

    if (dist > sector) dist = sector;

    final t = dist / sector;

    final val = (widget.min + t * (widget.max - widget.min)).round();

    setState(() => _current = val.toDouble());
    widget.onChanging(val);
    if (commit) widget.onChanged(val);
  }

  double _deg2rad(double deg) => deg * math.pi / 180.0;

  double _normalizeAngle(double a) {
    final twoPi = 2 * math.pi;
    a %= twoPi;
    if (a < 0) a += twoPi;
    return a;
  }
}

class _DialPainter extends CustomPainter {
  _DialPainter({
    required this.value,
    required this.min,
    required this.max,
    required this.startAngle,
    required this.sweepAngle,
    required this.strokeWidth,
    required this.knobRadius,
  });

  final double value;
  final double min;
  final double max;
  final double startAngle;
  final double sweepAngle;
  final double strokeWidth;
  final double knobRadius;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - strokeWidth / 2 - knobRadius / 2;
    final arcRect = Rect.fromCircle(center: center, radius: radius);

    final bgPaint = Paint()
      ..color = const Color(0xFF1F1F25)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = strokeWidth
      ..isAntiAlias = true;
    canvas.drawArc(arcRect, startAngle, sweepAngle, false, bgPaint);

    const cStart = Color(0xFFF5F5F3);
    const cMid   = Color(0xFFB0CB1F);
    const cEnd   = Color(0xFF809324);

    const double seamShift = 0.1;
    final gradient = SweepGradient(
      startAngle: 0.0,
      endAngle: 2 * math.pi + seamShift,
      colors: const [cStart, cMid, cEnd],
      stops: const [0.0,   0.6,  1.0],
      transform: GradientRotation(startAngle - seamShift),
    );
    final shader = gradient.createShader(arcRect);

    final t = ((value - min) / (max - min)).clamp(0.0, 1.0);

    final activePaint = Paint()
      ..shader = shader
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    final shadowPaint = Paint()
      ..color = HomeColors.brand
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);

    final glowRect = Rect.fromCircle(center: center, radius: radius + 0.5);

    if (t > 0) {
      final sweepActive = (t >= 0.999) ? sweepAngle : sweepAngle * t;
      canvas.drawArc(glowRect, startAngle, sweepActive, false, shadowPaint);
      canvas.drawArc(arcRect, startAngle, sweepActive, false, activePaint);
    }

    final angle = startAngle + sweepAngle * t;
    final knob = Offset(center.dx + radius * math.cos(angle), center.dy + radius * math.sin(angle));
    final knobPaint = Paint()..color = Colors.white;
    canvas.drawCircle(knob, knobRadius, knobPaint);
  }

  @override
  bool shouldRepaint(covariant _DialPainter old) {
    return value != old.value ||
        min != old.min ||
        max != old.max ||
        startAngle != old.startAngle ||
        sweepAngle != old.sweepAngle ||
        strokeWidth != old.strokeWidth ||
        knobRadius != old.knobRadius;
  }
}

class _DialOverlay extends StatelessWidget {
  const _DialOverlay({
    required this.size,
    required this.current,
    required this.min,
    required this.max,
    required this.onMinus,
    required this.onPlus,
    required this.onPower,
    required this.modeLabel,
    required this.header,
    required this.minLabel,
    required this.maxLabel,
  });

  final double size;
  final int current;
  final int min;
  final int max;
  final VoidCallback onMinus;
  final VoidCallback onPlus;
  final VoidCallback onPower;
  final String modeLabel;
  final String header;
  final String minLabel;
  final String maxLabel;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      ignoring: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 50),
          Text(
            header,
            style: TextStyle(
                color: Colors.white.withValues(alpha: 0.7), fontSize: 12, fontWeight: FontWeight.w400, letterSpacing: 0),
          ),
          const SizedBox(height: 12),

          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _roundIconButton('−', onMinus),
              const SizedBox(width: 15),
              RichText(
                text: TextSpan(
                  children: [
                    TextSpan(text: '$current', style: const TextStyle(
                        color: Colors.white, fontSize: 40, fontWeight: FontWeight.w400)),
                    const TextSpan(text: '  ℃', style: TextStyle(
                        color: Colors.white, fontSize: 20, fontWeight: FontWeight.w400)),
                  ],
                ),
              ),
              const SizedBox(width: 15),
              _roundIconButton('+', onPlus),
            ],
          ),

          const SizedBox(height: 8),
          Text(modeLabel, style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 14, fontWeight: FontWeight.w400)),

          SizedBox(
            height: 8,
          ),
          SizedBox(
            width: 126,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(minLabel, style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 14, fontWeight: FontWeight.w400)),
                const Spacer(),
                _powerButton(onPower),
                const Spacer(),
                Text(maxLabel, style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 14, fontWeight: FontWeight.w400)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _roundIconButton(String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 32, height: 32,
        decoration: BoxDecoration(
          color: const Color(0xFF252837),
          shape: BoxShape.circle,
          boxShadow: const [BoxShadow(color: Colors.black54, blurRadius: 6, offset: Offset(0, 2))],
        ),
        alignment: Alignment.center,
        child: Text(label, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w400)),
      ),
    );
  }

  Widget _powerButton(VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 62, height: 62,
        decoration: BoxDecoration(
          color: const Color(0xFF38383F),
          shape: BoxShape.circle,
          boxShadow: const [
            BoxShadow(color: Color(0xFF08080A), blurRadius: 12, offset: Offset(0, 6)),
            BoxShadow(color: Color(0xFF444446), blurRadius: 2, spreadRadius: -1),
          ],
          border: Border.all(color: Color(0xFF0B0B0D), width: 1),
        ),
        alignment: Alignment.center,
        child: Stack(
          alignment: Alignment.center,
          children: [
            SvgPicture.asset(
              'assets/icons/power_icon.svg',
              width: 26, height: 26,
              colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
            ),
          ],
        ),
      ),
    );
  }
}