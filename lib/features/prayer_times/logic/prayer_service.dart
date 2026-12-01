import 'package:adhan/adhan.dart';
import 'package:geolocator/geolocator.dart';

class PrayerTimesBundle {
  final PrayerTimes times;
  final Coordinates coordinates;
  final String methodName;
  final Prayer nextPrayer;
  final DateTime? nextPrayerTime;

  PrayerTimesBundle({
    required this.times,
    required this.coordinates,
    required this.methodName,
    required this.nextPrayer,
    required this.nextPrayerTime,
  });
}

class PrayerService {
  static Future<Position> getCurrentPosition() async {
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      // Fallback to Cairo, Egypt if location permission is denied
      return Position(
        longitude: 31.2357,
        latitude: 30.0444,
        timestamp: DateTime.now(),
        accuracy: 0,
        altitude: 0,
        altitudeAccuracy: 0,
        heading: 0,
        headingAccuracy: 0,
        speed: 0,
        speedAccuracy: 0,
      );
    }
    return Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.low),
    );
  }

  static CalculationParameters _paramsForMethod(CalculationMethod method) {
    final params = method.getParameters();
    params.madhab = Madhab.shafi;
    return params;
  }

  static Future<PrayerTimesBundle> loadTodayPrayers({
    CalculationMethod method = CalculationMethod.egyptian,
  }) async {
    final pos = await getCurrentPosition();
    final coords = Coordinates(pos.latitude, pos.longitude);
    final date = DateComponents.from(DateTime.now());
    final times = PrayerTimes(coords, date, _paramsForMethod(method));

    final next = times.nextPrayer();
    final nextTime = next != Prayer.none ? times.timeForPrayer(next) : null;

    return PrayerTimesBundle(
      times: times,
      coordinates: coords,
      methodName: methodLabel(method),
      nextPrayer: next,
      nextPrayerTime: nextTime,
    );
  }

  static String methodLabel(CalculationMethod method) {
    switch (method) {
      case CalculationMethod.egyptian:
        return 'الهيئة المصرية العامة للمساحة';
      case CalculationMethod.umm_al_qura:
        return 'أم القرى (السعودية)';
      case CalculationMethod.dubai:
        return 'الإمارات (دبي)';
      case CalculationMethod.muslim_world_league:
        return 'رابطة العالم الإسلامي';
      case CalculationMethod.north_america:
        return 'أمريكا الشمالية (ISNA)';
      default:
        return 'حساب فلكي معتمد';
    }
  }

  static String prayerArabicName(Prayer prayer) {
    switch (prayer) {
      case Prayer.fajr:
        return 'الفجر';
      case Prayer.sunrise:
        return 'الشروق';
      case Prayer.dhuhr:
        return 'الظهر';
      case Prayer.asr:
        return 'العصر';
      case Prayer.maghrib:
        return 'المغرب';
      case Prayer.isha:
        return 'العشاء';
      case Prayer.none:
        return 'الفجر (غداً)';
    }
  }
}
