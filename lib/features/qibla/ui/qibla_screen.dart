import '../../../core/l10n/app_strings.dart';
import 'dart:async';
import 'dart:math' as math;
import 'package:adhan/adhan.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/haptic_service.dart';
import '../../../core/services/web_compass_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../prayer_times/logic/prayer_service.dart';

class QiblaScreen extends ConsumerStatefulWidget {
  const QiblaScreen({super.key});

  @override
  ConsumerState<QiblaScreen> createState() => _QiblaScreenState();
}

class _QiblaScreenState extends ConsumerState<QiblaScreen> {
  double? _webHeading;
  bool _compassRequested = false;
  bool _wasAligned = false;
  Timer? _webPollTimer;

  @override
  void initState() {
    super.initState();
    if (kIsWeb) {
      _webPollTimer = Timer.periodic(const Duration(milliseconds: 80), (_) {
        final h = WebCompassService.getHeading();
        if (mounted && h != _webHeading) {
          setState(() => _webHeading = h);
        }
      });
    }
  }

  @override
  void dispose() {
    _webPollTimer?.cancel();
    super.dispose();
  }

  void _enableWebCompass() {
    WebCompassService.requestPermission();
    setState(() => _compassRequested = true);
  }

  Widget _buildCompassDial(double qiblaAngle, double? deviceHeading) {
    final hasHeading = deviceHeading != null;
    final diff = hasHeading ? ((qiblaAngle - deviceHeading + 360) % 360) : qiblaAngle;
    final signedDiff = diff > 180 ? diff - 360 : diff;
    final isAligned = hasHeading && signedDiff.abs() <= 5;

    if (isAligned && !_wasAligned) {
      _wasAligned = true;
      HapticService.onQiblaAligned();
    } else if (!isAligned) {
      _wasAligned = false;
    }

    return Column(
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          width: 270,
          height: 270,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                (isAligned ? AppTheme.emeraldPrimary : AppTheme.goldAccent)
                    .withValues(alpha: 0.14),
                Theme.of(context).cardTheme.color ?? const Color(0xFF131F24),
              ],
            ),
            border: Border.all(
              color: isAligned
                  ? AppTheme.emeraldPrimary
                  : AppTheme.goldAccent.withValues(alpha: 0.45),
              width: isAligned ? 4 : 2,
            ),
            boxShadow: [
              if (isAligned)
                BoxShadow(
                  color: AppTheme.emeraldPrimary.withValues(alpha: 0.38),
                  blurRadius: 36,
                  spreadRadius: 4,
                ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Cardinal letters rotating opposite to device heading
              Transform.rotate(
                angle: hasHeading ? (-deviceHeading * math.pi / 180) : 0,
                child: const SizedBox(
                  width: 230,
                  height: 230,
                  child: Stack(
                    children: [
                      Align(
                        alignment: Alignment.topCenter,
                        child: Text('N',
                            style: TextStyle(
                                color: Colors.redAccent,
                                fontWeight: FontWeight.bold)),
                      ),
                      Align(
                        alignment: Alignment.bottomCenter,
                        child: Text('S', style: TextStyle(color: Colors.grey)),
                      ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: Text('E', style: TextStyle(color: Colors.grey)),
                      ),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text('W', style: TextStyle(color: Colors.grey)),
                      ),
                    ],
                  ),
                ),
              ),
              // Qibla needle
              Transform.rotate(
                angle: (signedDiff * math.pi) / 180,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.navigation_rounded,
                      size: 88,
                      color: isAligned
                          ? AppTheme.emeraldPrimary
                          : AppTheme.goldAccent,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      S.tr(ref.watch(languageProvider), 'qibla_kaaba'),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        if (hasHeading)
          Text(
            isAligned
                ? S.tr(ref.watch(languageProvider), 'qibla_aligned')
                : 'أدِر الجهاز ${signedDiff > 0 ? "يميناً" : "يساراً"} بمقدار ${signedDiff.abs().toStringAsFixed(0)}°',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: isAligned ? AppTheme.emeraldPrimary : Colors.white,
                  fontWeight: FontWeight.bold,
                ),
          )
        else ...[
          Text(
            'زاوية القبلة من الشمال: ${qiblaAngle.toStringAsFixed(1)}°',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppTheme.goldAccent,
                  fontWeight: FontWeight.bold,
                ),
          ),
          if (kIsWeb) ...[
            const SizedBox(height: 14),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: AppTheme.emeraldPrimary,
                foregroundColor: Colors.white,
              ),
              onPressed: _enableWebCompass,
              icon: const Icon(Icons.explore_rounded),
              label: Text(
                _compassRequested
                    ? 'حرّك الجهاز لتفعيل البوصلة...'
                    : S.tr(ref.watch(languageProvider), 'qibla_enable'),
              ),
            ),
          ],
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final country = ref.watch(selectedCountryProvider);
    final lang = ref.watch(languageProvider);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: FutureBuilder<PrayerTimesBundle>(
          future: PrayerService.loadTodayPrayers(country: country),
          builder: (context, snap) {
            final coords =
                snap.data?.coordinates ?? Coordinates(30.0444, 31.2357);
            final qiblaAngle = Qibla(coords).direction;
            final label = snap.data?.locationLabel ?? '🇪🇬 مصر (القاهرة)';

            return Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      S.tr(lang, 'qibla_title'),
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    Text(
                      label,
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: AppTheme.goldAccent),
                    ),
                  ],
                ),
                const Spacer(),
                if (kIsWeb)
                  _buildCompassDial(qiblaAngle, _webHeading)
                else
                  StreamBuilder<CompassEvent>(
                    stream: FlutterCompass.events,
                    builder: (context, compassSnap) {
                      return _buildCompassDial(
                        qiblaAngle,
                        compassSnap.data?.heading,
                      );
                    },
                  ),
                const Spacer(),
                Text(
                  S.tr(lang, 'qibla_tip'),
                  textAlign: TextAlign.center,
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: Colors.grey),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
