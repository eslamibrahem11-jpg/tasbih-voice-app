import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  static bool _initialized = false;

  static Future<void> init() async {
    if (kIsWeb || _initialized) return;

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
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
    _initialized = true;
  }

  static Future<void> showMilestoneNotification({
    required String dhikrTitle,
    required int count,
  }) async {
    if (kIsWeb) return;
    if (!_initialized) await init();

    const androidDetails = AndroidNotificationDetails(
      'tasbih_milestones',
      'تنبيهات إتمام الأذكار',
      channelDescription: 'إشعار عند الوصول للعدد المستهدف في التسبيح',
      importance: Importance.high,
      priority: Priority.high,
      playSound: true,
    );
    const iosDetails = DarwinNotificationDetails(presentSound: true);

    await _plugin.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      'تقبل الله ذكرك',
      'أتممت $count من "$dhikrTitle"',
      const NotificationDetails(android: androidDetails, iOS: iosDetails),
    );
  }
}
