import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  static bool _initialized = false;

  static Future<void> init() async {
    if (kIsWeb || _initialized) return;
    try {
      tzdata.initializeTimeZones();
      final offsetMs = DateTime.now().timeZoneOffset.inMilliseconds;
      final loc = tz.timeZoneDatabase.locations.values.firstWhere(
        (l) => l.currentTimeZone.offset == offsetMs,
        orElse: () => tz.getLocation('UTC'),
      );
      tz.setLocalLocation(loc);
    } catch (_) {}

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );
    await _plugin.initialize(initSettings);
    try {
      await _plugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
    } catch (_) {}
    _initialized = true;
    await scheduleDailyReminders();
  }

  static Future<void> showMilestoneNotification({
    required String dhikrTitle,
    required int count,
  }) async {
    if (kIsWeb) return;
    if (!_initialized) await init();

    // playSound: false on Android so it NEVER steals AudioFocus from the voice mic (ChimeService plays our soft chime!)
    const androidDetails = AndroidNotificationDetails(
      'tasbih_milestones_silent',
      'تنبيهات إتمام الذكر',
      channelDescription: 'إشعار عند الوصول للهدف المحدد في التسبيح',
      importance: Importance.high,
      priority: Priority.high,
      playSound: false,
    );
    const iosDetails = DarwinNotificationDetails(presentSound: false);

    await _plugin.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      'تقبل الله ذكرك',
      'أتممت $count من "$dhikrTitle"',
      const NotificationDetails(android: androidDetails, iOS: iosDetails),
    );
  }

  static Future<void> scheduleDailyReminders() async {
    if (kIsWeb) return;
    if (!_initialized) await init();

    const androidDetails = AndroidNotificationDetails(
      'zad_daily_reminders',
      'أذكار الصباح والمساء والتسبيح',
      channelDescription: 'تذكيرات يومية لأذكار الصباح والمساء والنوم والتسبيح',
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
    );
    const iosDetails = DarwinNotificationDetails(presentSound: true);
    const details = NotificationDetails(android: androidDetails, iOS: iosDetails);

    final schedules = <(int, int, int, String, String)>[
      (101, 7, 30, 'أذكار الصباح ☀️', 'صبّحك الله بالخير، لا تنسَ أذكار الصباح لتبدأ يومك ببركة وطمأنينة'),
      (102, 17, 30, 'أذكار المساء 🌙', 'مساؤك بركة وسكينة، حان وقت أذكار المساء'),
      (103, 22, 30, 'ذكر الله قبل النوم 🌌', 'اختم يومك بالاستغفار والتسبيح وأذكار النوم'),
      (201, 9, 0, 'تذكير بالتسبيح 📿', 'سبحان الله وبحمده، خذ دقيقة لذكر الله الآن'),
      (202, 14, 0, 'تذكير بالتسبيح 📿', 'الحمد لله والله أكبر، رطّب لسانك بذكر الله'),
      (203, 19, 0, 'تذكير بالتسبيح 📿', 'أستغفر الله العظيم، لا تنسَ وردك من التسبيح'),
      (204, 0, 0, 'تذكير بالتسبيح 📿', 'اللهم صلّ وسلّم على نبينا محمد ﷺ'),
    ];

    final now = tz.TZDateTime.now(tz.local);
    for (final (id, hour, minute, title, body) in schedules) {
      var next = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
      if (next.isBefore(now)) {
        next = next.add(const Duration(days: 1));
      }
      try {
        await _plugin.zonedSchedule(
          id,
          title,
          body,
          next,
          details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
          matchDateTimeComponents: DateTimeComponents.time,
        );
      } catch (_) {}
    }
  }

  static Future<void> cancelDailyReminders() async {
    if (kIsWeb) return;
    for (final id in [101, 102, 103, 201, 202, 203, 204]) {
      try {
        await _plugin.cancel(id);
      } catch (_) {}
    }
  }
}
