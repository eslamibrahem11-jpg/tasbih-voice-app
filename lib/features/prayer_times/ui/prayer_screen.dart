import 'package:adhan/adhan.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../logic/prayer_service.dart';

class PrayerScreen extends StatefulWidget {
  const PrayerScreen({super.key});

  @override
  State<PrayerScreen> createState() => _PrayerScreenState();
}

class _PrayerScreenState extends State<PrayerScreen> {
  CalculationMethod _method = CalculationMethod.egyptian;
  Future<PrayerTimesBundle>? _future;

  @override
  void initState() {
    super.initState();
    _future = PrayerService.loadTodayPrayers(method: _method);
  }

  void _changeMethod(CalculationMethod method) {
    setState(() {
      _method = method;
      _future = PrayerService.loadTodayPrayers(method: _method);
    });
  }

  @override
  Widget build(BuildContext context) {
    final formatter = DateFormat('hh:mm a', 'ar');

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
                  'مواقيت الصلاة',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                DropdownButton<CalculationMethod>(
                  value: _method,
                  underline: const SizedBox.shrink(),
                  items: const [
                    DropdownMenuItem(
                      value: CalculationMethod.egyptian,
                      child: Text('مصر'),
                    ),
                    DropdownMenuItem(
                      value: CalculationMethod.umm_al_qura,
                      child: Text('السعودية'),
                    ),
                    DropdownMenuItem(
                      value: CalculationMethod.dubai,
                      child: Text('الإمارات'),
                    ),
                    DropdownMenuItem(
                      value: CalculationMethod.muslim_world_league,
                      child: Text('عالمي'),
                    ),
                    DropdownMenuItem(
                      value: CalculationMethod.north_america,
                      child: Text('أمريكا الشمالية'),
                    ),
                  ],
                  onChanged: (m) {
                    if (m != null) _changeMethod(m);
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),
            Expanded(
              child: FutureBuilder<PrayerTimesBundle>(
                future: _future,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (!snapshot.hasData) {
                    return const Center(
                      child: Text('تعذر تحديد الموقع لحساب المواقيت'),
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
                      // Next Prayer Highlight Card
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
                            const Text(
                              'الصلاة القادمة',
                              style: TextStyle(color: Colors.white70, fontSize: 13),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  PrayerService.prayerArabicName(bundle.nextPrayer),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 28,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                if (bundle.nextPrayerTime != null)
                                  Text(
                                    formatter.format(bundle.nextPrayerTime!),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 22,
                                      fontWeight: FontWeight.w700,
                                    ),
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
                              ? AppTheme.emeraldPrimary.withOpacity(0.14)
                              : null,
                          child: ListTile(
                            leading: Icon(
                              row.$3,
                              color: isNext
                                  ? AppTheme.emeraldPrimary
                                  : AppTheme.goldAccent,
                            ),
                            title: Text(
                              PrayerService.prayerArabicName(row.$1),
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
