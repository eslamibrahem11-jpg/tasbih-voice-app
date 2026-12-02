import 'package:adhan/adhan.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/world_countries.dart';

class PrayerTimesBundle {
  final PrayerTimes times;
  final Coordinates coordinates;
  final String locationLabel;
  final String methodName;
  final Prayer nextPrayer;
  final DateTime? nextPrayerTime;

  PrayerTimesBundle({
    required this.times,
    required this.coordinates,
    required this.locationLabel,
    required this.methodName,
    required this.nextPrayer,
    required this.nextPrayerTime,
  });
}

/// null means "Use Current GPS Location", otherwise uses the selected country.
class SelectedCountryNotifier extends StateNotifier<CountryPrayerPreset?> {
  SelectedCountryNotifier() : super(kWorldCountries.first) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final savedCode = prefs.getString('selected_country_code');
    if (savedCode == 'GPS') {
      state = null;
    } else if (savedCode != null) {
      final found = kWorldCountries.where((c) => c.code == savedCode);
      if (found.isNotEmpty) state = found.first;
    }
  }

  Future<void> selectCountry(CountryPrayerPreset? country) async {
    state = country;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('selected_country_code', country?.code ?? 'GPS');
  }
}

final selectedCountryProvider =
    StateNotifierProvider<SelectedCountryNotifier, CountryPrayerPreset?>(
  (ref) => SelectedCountryNotifier(),
);

class PrayerService {
  static Future<Position> getCurrentPosition() async {
    try {
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission != LocationPermission.denied &&
          permission != LocationPermission.deniedForever) {
        return await Geolocator.getCurrentPosition(
          locationSettings:
              const LocationSettings(accuracy: LocationAccuracy.low),
        );
      }
    } catch (_) {}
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

  static CalculationParameters _paramsForMethod(CalculationMethod method) {
    final params = method.getParameters();
    params.madhab = Madhab.shafi;
    return params;
  }

  static Future<PrayerTimesBundle> loadTodayPrayers({
    CountryPrayerPreset? country,
  }) async {
    Coordinates coords;
    CalculationMethod method;
    String label;

    if (country != null) {
      coords = Coordinates(country.lat, country.lng);
      method = country.method;
      label = '${country.flag} ${country.nameAr}';
    } else {
      final pos = await getCurrentPosition();
      coords = Coordinates(pos.latitude, pos.longitude);
      method = CalculationMethod.egyptian;
      label = '📍 موقعك الحالي (GPS)';
    }

    final date = DateComponents.from(DateTime.now());
    final times = PrayerTimes(coords, date, _paramsForMethod(method));

    final next = times.nextPrayer();
    final nextTime = next != Prayer.none ? times.timeForPrayer(next) : null;

    return PrayerTimesBundle(
      times: times,
      coordinates: coords,
      locationLabel: label,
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
        return 'تقويم أم القرى';
      case CalculationMethod.dubai:
        return 'الإمارات (دبي)';
      case CalculationMethod.kuwait:
        return 'الكويت';
      case CalculationMethod.qatar:
        return 'قطر';
      case CalculationMethod.turkey:
        return 'رئاسة الشؤون الدينية التركية';
      case CalculationMethod.karachi:
        return 'جامعة العلوم الإسلامية بكراتشي';
      case CalculationMethod.singapore:
        return 'مجلس الشؤون الإسلامية بسنغافورة';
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
