import 'dart:async';
import '../../../core/l10n/app_strings.dart';
import 'package:adhan/adhan.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../data/world_countries.dart';
import '../logic/prayer_service.dart';

class PrayerScreen extends ConsumerWidget {
  const PrayerScreen({super.key});

  void _openCountryPicker(BuildContext context, WidgetRef ref) {
    String query = '';
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final filtered = kWorldCountries.where((c) {
            final q = query.trim().toLowerCase();
            if (q.isEmpty) return true;
            return c.nameAr.toLowerCase().contains(q) ||
                c.nameEn.toLowerCase().contains(q);
          }).toList();

          return DraggableScrollableSheet(
            initialChildSize: 0.78,
            maxChildSize: 0.92,
            minChildSize: 0.5,
            expand: false,
            builder: (_, scrollCtrl) => Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
              child: Column(
                children: [
                  Text(
                    'اختر الدولة لحساب المواقيت',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    decoration: InputDecoration(
                      hintText: 'ابحث باسم الدولة (عربي أو إنجليزي)...',
                      prefixIcon: const Icon(Icons.search_rounded),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onChanged: (v) => setSheetState(() => query = v),
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: ListView.builder(
                      controller: scrollCtrl,
                      itemCount: filtered.length + 1,
                      itemBuilder: (_, index) {
                        if (index == 0) {
                          return ListTile(
                            leading: const Text('📍', style: TextStyle(fontSize: 22)),
                            title: const Text(
                              'استخدام موقعي الحالي (GPS)',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            onTap: () {
                              ref
                                  .read(selectedCountryProvider.notifier)
                                  .selectCountry(null);
                              Navigator.pop(ctx);
                            },
                          );
                        }
                        final c = filtered[index - 1];
                        return ListTile(
                          leading: Text(c.flag, style: const TextStyle(fontSize: 22)),
                          title: Text(c.nameAr),
                          subtitle: Text(
                            c.nameEn,
                            style: const TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                          onTap: () {
                            ref
                                .read(selectedCountryProvider.notifier)
                                .selectCountry(c);
                            Navigator.pop(ctx);
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedCountry = ref.watch(selectedCountryProvider);
    final lang = ref.watch(languageProvider);
    final formatter = DateFormat('hh:mm a', lang.code);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  S.tr(lang, 'prayer_title'),
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                FilledButton.tonalIcon(
                  onPressed: () => _openCountryPicker(context, ref),
                  icon: const Icon(Icons.public_rounded, size: 18),
                  label: Text(
                    selectedCountry != null
                        ? '${selectedCountry.flag} ${selectedCountry.nameAr.split(' ').first}'
                        : '📍 موقعي',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Expanded(
              child: FutureBuilder<PrayerTimesBundle>(
                future: PrayerService.loadTodayPrayers(country: selectedCountry),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (!snapshot.hasData) {
                    return const Center(
                      child: Text('تعذر حساب المواقيت'),
                    );
                  }

                  final bundle = snapshot.data!;
                  final rows = [
                    (Prayer.fajr, bundle.times.fajr, Icons.nightlight_round),
                    (Prayer.sunrise, bundle.times.sunrise, Icons.wb_twilight_rounded),
                    (Prayer.dhuhr, bundle.times.dhuhr, Icons.wb_sunny_rounded),
                    (Prayer.asr, bundle.times.asr, Icons.sunny_snowing),
                    (Prayer.maghrib, bundle.times.maghrib, Icons.nights_stay_rounded),
                    (Prayer.isha, bundle.times.isha, Icons.dark_mode_rounded),
                  ];

                  return ListView(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(24),
                          gradient: const LinearGradient(
                            colors: [AppTheme.emeraldDeep, AppTheme.emeraldPrimary],
                            begin: Alignment.topRight,
                            end: Alignment.bottomLeft,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              bundle.locationLabel,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '${S.tr(lang, 'next_prayer')}: ${S.tr(lang, bundle.nextPrayer == Prayer.none ? 'fajr' : bundle.nextPrayer.name)}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                if (bundle.nextPrayerTime != null)
                                  Column(
  crossAxisAlignment: CrossAxisAlignment.end,
  children: [
    Text(
                                    formatter.format(bundle.nextPrayerTime!),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 20,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
    const SizedBox(height: 6),
    _NextPrayerCountdown(target: bundle.nextPrayerTime!, isArabic: lang.name.startsWith('ar')),
  ],
),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              bundle.methodName,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      ...rows.map((row) {
                        final isNext = row.$1 == bundle.nextPrayer;
                        return Card(
                          margin: const EdgeInsets.only(bottom: 10),
                          color: isNext
                              ? AppTheme.emeraldPrimary.withValues(alpha: 0.14)
                              : null,
                          child: ListTile(
                            leading: Icon(
                              row.$3,
                              color: isNext
                                  ? AppTheme.emeraldPrimary
                                  : AppTheme.goldAccent,
                            ),
                            title: Text(
                              S.tr(lang, row.$1.name),
                              style: TextStyle(
                                fontWeight:
                                    isNext ? FontWeight.bold : FontWeight.w500,
                              ),
                            ),
                            trailing: Text(
                              formatter.format(row.$2),
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: isNext ? AppTheme.emeraldPrimary : null,
                              ),
                            ),
                          ),
                        );
                      }),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}


class _NextPrayerCountdown extends StatefulWidget {
  final DateTime target;
  final bool isArabic;
  const _NextPrayerCountdown({required this.target, required this.isArabic});
  @override
  State<_NextPrayerCountdown> createState() => _NextPrayerCountdownState();
}

class _NextPrayerCountdownState extends State<_NextPrayerCountdown> {
  Timer? _t;
  @override
  void initState() {
    super.initState();
    _t = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }
  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    var d = widget.target.difference(DateTime.now());
    if (d.isNegative) d = Duration.zero;
    final h = d.inHours.toString().padLeft(2, '0');
    final m = (d.inMinutes % 60).toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    final lbl = widget.isArabic ? 'متبقي $h:$m:$s' : '$h:$m:$s';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.black26,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.timer_outlined, size: 13, color: Colors.white),
          const SizedBox(width: 4),
          Text(lbl, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
