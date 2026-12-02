import '../../../core/l10n/app_strings.dart';
import 'dart:async';
import 'package:adhan/adhan.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../data/world_countries.dart';
import '../logic/prayer_service.dart';

class NextPrayerBanner extends ConsumerStatefulWidget {
  const NextPrayerBanner({super.key});

  @override
  ConsumerState<NextPrayerBanner> createState() => _NextPrayerBannerState();
}

class _NextPrayerBannerState extends ConsumerState<NextPrayerBanner> {
  String _prayerName = '...';
  DateTime? _targetTime;
  Duration _remaining = Duration.zero;
  Timer? _timer;
  String? _loadedCountryCode;

  Future<void> _loadNextPrayer(CountryPrayerPreset? country) async {
    try {
      final bundle = await PrayerService.loadTodayPrayers(country: country);
      DateTime? target = bundle.nextPrayerTime;
      Prayer next = bundle.nextPrayer;

      if (target == null || next == Prayer.none) {
        final tomorrow = DateComponents.from(
          DateTime.now().add(const Duration(days: 1)),
        );
        final method = country?.method ?? CalculationMethod.egyptian;
        final params = method.getParameters()..madhab = Madhab.shafi;
        final tomorrowTimes = PrayerTimes(bundle.coordinates, tomorrow, params);
        target = tomorrowTimes.fajr;
        next = Prayer.fajr;
      }

      if (!mounted) return;
      setState(() {
        _prayerName = PrayerService.prayerArabicName(next);
        _targetTime = target;
        _remaining = target!.difference(DateTime.now());
      });

      _timer?.cancel();
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!mounted || _targetTime == null) return;
        final diff = _targetTime!.difference(DateTime.now());
        if (diff.isNegative) {
          _loadNextPrayer(ref.read(selectedCountryProvider));
        } else {
          setState(() => _remaining = diff);
        }
      });
    } catch (_) {}
  }

  String _formatDuration(Duration d) {
    final h = d.inHours.toString().padLeft(2, '0');
    final m = (d.inMinutes % 60).toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final country = ref.watch(selectedCountryProvider);
    final lang = ref.watch(languageProvider);
    final code = country?.code ?? 'GPS';
    if (_loadedCountryCode != code) {
      _loadedCountryCode = code;
      Future.microtask(() => _loadNextPrayer(country));
    }

    if (_targetTime == null) return const SizedBox.shrink();
    final timeStr = DateFormat('hh:mm a', 'ar').format(_targetTime!);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      decoration: BoxDecoration(
        color: AppTheme.emeraldPrimary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppTheme.emeraldPrimary.withValues(alpha: 0.22),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              const Icon(
                Icons.mosque_rounded,
                size: 17,
                color: AppTheme.emeraldPrimary,
              ),
              const SizedBox(width: 8),
              Text(
                '${S.tr(lang, 'next_prayer')}: $_prayerName ($timeStr)',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            decoration: BoxDecoration(
              color: AppTheme.goldAccent.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              _formatDuration(_remaining),
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: AppTheme.goldAccent,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
