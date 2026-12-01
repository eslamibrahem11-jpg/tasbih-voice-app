import 'dart:math' as math;
import 'package:adhan/adhan.dart';
import 'package:flutter/material.dart';
import 'package:flutter_compass/flutter_compass.dart';
import '../../../core/services/haptic_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../prayer_times/logic/prayer_service.dart';

class QiblaScreen extends StatefulWidget {
  const QiblaScreen({super.key});

  @override
  State<QiblaScreen> createState() => _QiblaScreenState();
}

class _QiblaScreenState extends State<QiblaScreen> {
  double? _qiblaDirection;
  bool _wasAligned = false;

  @override
  void initState() {
    super.initState();
    _loadQibla();
  }

  Future<void> _loadQibla() async {
    final pos = await PrayerService.getCurrentPosition();
    final qibla = Qibla(Coordinates(pos.latitude, pos.longitude));
    if (mounted) {
      setState(() => _qiblaDirection = qibla.direction);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                'اتجاه القبلة',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ),
            const Spacer(),
            if (_qiblaDirection == null)
              const CircularProgressIndicator()
            else
              StreamBuilder<CompassEvent>(
                stream: FlutterCompass.events,
                builder: (context, snapshot) {
                  final heading = snapshot.data?.heading ?? 0;
                  final diff = (_qiblaDirection! - heading + 360) % 360;
                  final signedDiff = diff > 180 ? diff - 360 : diff;
                  final isAligned = signedDiff.abs() <= 4;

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
                        width: 260,
                        height: 260,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Theme.of(context).cardTheme.color,
                          border: Border.all(
                            color: isAligned
                                ? AppTheme.emeraldPrimary
                                : AppTheme.goldAccent.withOpacity(0.4),
                            width: isAligned ? 4 : 2,
                          ),
                          boxShadow: [
                            if (isAligned)
                              BoxShadow(
                                color: AppTheme.emeraldPrimary.withOpacity(0.35),
                                blurRadius: 32,
                                spreadRadius: 4,
                              ),
                          ],
                        ),
                        child: Transform.rotate(
                          angle: (signedDiff * math.pi) / 180,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.navigation_rounded,
                                size: 92,
                                color: isAligned
                                    ? AppTheme.emeraldPrimary
                                    : AppTheme.goldAccent,
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'الكعبة المشرفة',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        isAligned
                            ? 'أنت الآن في اتجاه القبلة تماماً'
                            : 'لف الموبايل ${signedDiff > 0 ? "يميناً" : "يساراً"} بمقدار ${signedDiff.abs().toStringAsFixed(0)}°',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: isAligned
                                  ? AppTheme.emeraldPrimary
                                  : Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'زاوية القبلة من الشمال: ${_qiblaDirection!.toStringAsFixed(1)}°',
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: Colors.grey),
                      ),
                    ],
                  );
                },
              ),
            const Spacer(),
            Text(
              'نصيحة: حرّك الموبايل على شكل رقم 8 لو البوصلة محتاجة معايرة.',
              textAlign: TextAlign.center,
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
