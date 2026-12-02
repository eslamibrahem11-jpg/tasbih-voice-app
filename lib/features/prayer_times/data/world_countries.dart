import 'package:adhan/adhan.dart';

class CountryPrayerPreset {
  final String code;
  final String nameAr;
  final String nameEn;
  final String flag;
  final double lat;
  final double lng;
  final CalculationMethod method;

  const CountryPrayerPreset({
    required this.code,
    required this.nameAr,
    required this.nameEn,
    required this.flag,
    required this.lat,
    required this.lng,
    required this.method,
  });
}

const List<CountryPrayerPreset> kWorldCountries = [
  // Arab Countries
  CountryPrayerPreset(code: 'EG', nameAr: 'مصر (القاهرة)', nameEn: 'Egypt', flag: '🇪🇬', lat: 30.0444, lng: 31.2357, method: CalculationMethod.egyptian),
  CountryPrayerPreset(code: 'SA', nameAr: 'السعودية (الرياض)', nameEn: 'Saudi Arabia', flag: '🇸🇦', lat: 24.7136, lng: 46.6753, method: CalculationMethod.umm_al_qura),
  CountryPrayerPreset(code: 'SA_MK', nameAr: 'السعودية (مكة المكرمة)', nameEn: 'Makkah', flag: '🇸🇦', lat: 21.4225, lng: 39.8262, method: CalculationMethod.umm_al_qura),
  CountryPrayerPreset(code: 'AE', nameAr: 'الإمارات (دبي)', nameEn: 'UAE', flag: '🇦🇪', lat: 25.2048, lng: 55.2708, method: CalculationMethod.dubai),
  CountryPrayerPreset(code: 'KW', nameAr: 'الكويت', nameEn: 'Kuwait', flag: '🇰🇼', lat: 29.3759, lng: 47.9774, method: CalculationMethod.kuwait),
  CountryPrayerPreset(code: 'QA', nameAr: 'قطر (الدوحة)', nameEn: 'Qatar', flag: '🇶🇦', lat: 25.2854, lng: 51.5310, method: CalculationMethod.qatar),
  CountryPrayerPreset(code: 'BH', nameAr: 'البحرين', nameEn: 'Bahrain', flag: '🇧🇭', lat: 26.2285, lng: 50.5860, method: CalculationMethod.umm_al_qura),
  CountryPrayerPreset(code: 'OM', nameAr: 'عُمان (مسقط)', nameEn: 'Oman', flag: '🇴🇲', lat: 23.5880, lng: 58.3829, method: CalculationMethod.umm_al_qura),
  CountryPrayerPreset(code: 'JO', nameAr: 'الأردن (عمّان)', nameEn: 'Jordan', flag: '🇯🇴', lat: 31.9454, lng: 35.9284, method: CalculationMethod.muslim_world_league),
  CountryPrayerPreset(code: 'PS', nameAr: 'فلسطين (القدس)', nameEn: 'Palestine', flag: '🇵🇸', lat: 31.7683, lng: 35.2137, method: CalculationMethod.egyptian),
  CountryPrayerPreset(code: 'LB', nameAr: 'لبنان (بيروت)', nameEn: 'Lebanon', flag: '🇱🇧', lat: 33.8938, lng: 35.5018, method: CalculationMethod.egyptian),
  CountryPrayerPreset(code: 'SY', nameAr: 'سوريا (دمشق)', nameEn: 'Syria', flag: '🇸🇾', lat: 33.5138, lng: 36.2765, method: CalculationMethod.egyptian),
  CountryPrayerPreset(code: 'IQ', nameAr: 'العراق (بغداد)', nameEn: 'Iraq', flag: '🇮🇶', lat: 33.3152, lng: 44.3661, method: CalculationMethod.muslim_world_league),
  CountryPrayerPreset(code: 'YE', nameAr: 'اليمن (صنعاء)', nameEn: 'Yemen', flag: '🇾🇪', lat: 15.3694, lng: 44.1910, method: CalculationMethod.umm_al_qura),
  CountryPrayerPreset(code: 'SD', nameAr: 'السودان (الخرطوم)', nameEn: 'Sudan', flag: '🇸🇩', lat: 15.5007, lng: 32.5599, method: CalculationMethod.egyptian),
  CountryPrayerPreset(code: 'LY', nameAr: 'ليبيا (طرابلس)', nameEn: 'Libya', flag: '🇱🇾', lat: 32.8872, lng: 13.1913, method: CalculationMethod.egyptian),
  CountryPrayerPreset(code: 'TN', nameAr: 'تونس', nameEn: 'Tunisia', flag: '🇹🇳', lat: 36.8065, lng: 10.1815, method: CalculationMethod.muslim_world_league),
  CountryPrayerPreset(code: 'DZ', nameAr: 'الجزائر', nameEn: 'Algeria', flag: '🇩🇿', lat: 36.7538, lng: 3.0588, method: CalculationMethod.muslim_world_league),
  CountryPrayerPreset(code: 'MA', nameAr: 'المغرب (الرباط)', nameEn: 'Morocco', flag: '🇲🇦', lat: 34.0209, lng: -6.8416, method: CalculationMethod.muslim_world_league),
  CountryPrayerPreset(code: 'MR', nameAr: 'موريتانيا (نواكشوط)', nameEn: 'Mauritania', flag: '🇲🇷', lat: 18.0735, lng: -15.9582, method: CalculationMethod.muslim_world_league),
  CountryPrayerPreset(code: 'SO', nameAr: 'الصومال (مقديشو)', nameEn: 'Somalia', flag: '🇸🇴', lat: 2.0469, lng: 45.3182, method: CalculationMethod.muslim_world_league),
  CountryPrayerPreset(code: 'DJ', nameAr: 'جيبوتي', nameEn: 'Djibouti', flag: '🇩🇯', lat: 11.5721, lng: 43.1456, method: CalculationMethod.muslim_world_league),
  CountryPrayerPreset(code: 'KM', nameAr: 'جزر القمر', nameEn: 'Comoros', flag: '🇰🇲', lat: -11.7172, lng: 43.2473, method: CalculationMethod.muslim_world_league),

  // Major Muslim Countries
  CountryPrayerPreset(code: 'TR', nameAr: 'تركيا (إسطنبول)', nameEn: 'Turkey', flag: '🇹🇷', lat: 41.0082, lng: 28.9784, method: CalculationMethod.turkey),
  CountryPrayerPreset(code: 'ID', nameAr: 'إندونيسيا (جاكرتا)', nameEn: 'Indonesia', flag: '🇮🇩', lat: -6.2088, lng: 106.8456, method: CalculationMethod.singapore),
  CountryPrayerPreset(code: 'MY', nameAr: 'ماليزيا (كوالالمبور)', nameEn: 'Malaysia', flag: '🇲🇾', lat: 3.1390, lng: 101.6869, method: CalculationMethod.singapore),
  CountryPrayerPreset(code: 'PK', nameAr: 'باكستان (إسلام آباد)', nameEn: 'Pakistan', flag: '🇵🇰', lat: 33.6844, lng: 73.0479, method: CalculationMethod.karachi),
  CountryPrayerPreset(code: 'BD', nameAr: 'بنغلاديش (دكا)', nameEn: 'Bangladesh', flag: '🇧🇩', lat: 23.8103, lng: 90.4125, method: CalculationMethod.karachi),
  CountryPrayerPreset(code: 'IN', nameAr: 'الهند (نيودلهي)', nameEn: 'India', flag: '🇮🇳', lat: 28.6139, lng: 77.2090, method: CalculationMethod.karachi),
  CountryPrayerPreset(code: 'IN_CH', nameAr: 'الهند (تشيناي)', nameEn: 'India - Chennai', flag: '🇮🇳', lat: 13.0827, lng: 80.2707, method: CalculationMethod.karachi),
  CountryPrayerPreset(code: 'IR', nameAr: 'إيران (طهران)', nameEn: 'Iran', flag: '🇮🇷', lat: 35.6892, lng: 51.3890, method: CalculationMethod.tehran),
  CountryPrayerPreset(code: 'AF', nameAr: 'أفغانستان (كابول)', nameEn: 'Afghanistan', flag: '🇦🇫', lat: 34.5553, lng: 69.2075, method: CalculationMethod.karachi),
  CountryPrayerPreset(code: 'UZ', nameAr: 'أوزبكستان (طشقند)', nameEn: 'Uzbekistan', flag: '🇺🇿', lat: 41.2995, lng: 69.2401, method: CalculationMethod.muslim_world_league),
  CountryPrayerPreset(code: 'KZ', nameAr: 'كازاخستان (أستانا)', nameEn: 'Kazakhstan', flag: '🇰🇿', lat: 51.1605, lng: 71.4704, method: CalculationMethod.muslim_world_league),
  CountryPrayerPreset(code: 'AZ', nameAr: 'أذربيجان (باكو)', nameEn: 'Azerbaijan', flag: '🇦🇿', lat: 40.4093, lng: 49.8671, method: CalculationMethod.muslim_world_league),
  CountryPrayerPreset(code: 'NG', nameAr: 'نيجيريا (أبوجا)', nameEn: 'Nigeria', flag: '🇳🇬', lat: 9.0765, lng: 7.3986, method: CalculationMethod.egyptian),
  CountryPrayerPreset(code: 'SN', nameAr: 'السنغال (داكار)', nameEn: 'Senegal', flag: '🇸🇳', lat: 14.7167, lng: -17.4677, method: CalculationMethod.muslim_world_league),
  CountryPrayerPreset(code: 'BN', nameAr: 'بروناي', nameEn: 'Brunei', flag: '🇧🇳', lat: 4.9031, lng: 114.9398, method: CalculationMethod.singapore),
  CountryPrayerPreset(code: 'MV', nameAr: 'المالديف', nameEn: 'Maldives', flag: '🇲🇻', lat: 4.1755, lng: 73.5093, method: CalculationMethod.karachi),
  CountryPrayerPreset(code: 'BA', nameAr: 'البوسنة والهرسك', nameEn: 'Bosnia', flag: '🇧🇦', lat: 43.8563, lng: 18.4131, method: CalculationMethod.muslim_world_league),
  CountryPrayerPreset(code: 'AL', nameAr: 'ألبانيا (تيرانا)', nameEn: 'Albania', flag: '🇦🇱', lat: 41.3275, lng: 19.8187, method: CalculationMethod.muslim_world_league),

  // Europe
  CountryPrayerPreset(code: 'GB', nameAr: 'بريطانيا (لندن)', nameEn: 'United Kingdom', flag: '🇬🇧', lat: 51.5074, lng: -0.1278, method: CalculationMethod.muslim_world_league),
  CountryPrayerPreset(code: 'DE', nameAr: 'ألمانيا (برلين)', nameEn: 'Germany', flag: '🇩🇪', lat: 52.5200, lng: 13.4050, method: CalculationMethod.muslim_world_league),
  CountryPrayerPreset(code: 'FR', nameAr: 'فرنسا (باريس)', nameEn: 'France', flag: '🇫🇷', lat: 48.8566, lng: 2.3522, method: CalculationMethod.muslim_world_league),
  CountryPrayerPreset(code: 'IT', nameAr: 'إيطاليا (روما)', nameEn: 'Italy', flag: '🇮🇹', lat: 41.9028, lng: 12.4964, method: CalculationMethod.muslim_world_league),
  CountryPrayerPreset(code: 'ES', nameAr: 'إسبانيا (مدريد)', nameEn: 'Spain', flag: '🇪🇸', lat: 40.4168, lng: -3.7038, method: CalculationMethod.muslim_world_league),
  CountryPrayerPreset(code: 'NL', nameAr: 'هولندا (أمستردام)', nameEn: 'Netherlands', flag: '🇳🇱', lat: 52.3676, lng: 4.9041, method: CalculationMethod.muslim_world_league),
  CountryPrayerPreset(code: 'BE', nameAr: 'بلجيكا (بروكسل)', nameEn: 'Belgium', flag: '🇧🇪', lat: 50.8503, lng: 4.3517, method: CalculationMethod.muslim_world_league),
  CountryPrayerPreset(code: 'SE', nameAr: 'السويد (ستوكهولم)', nameEn: 'Sweden', flag: '🇸🇪', lat: 59.3293, lng: 18.0686, method: CalculationMethod.muslim_world_league),
  CountryPrayerPreset(code: 'NO', nameAr: 'النرويج (أوسلو)', nameEn: 'Norway', flag: '🇳🇴', lat: 59.9139, lng: 10.7522, method: CalculationMethod.muslim_world_league),
  CountryPrayerPreset(code: 'DK', nameAr: 'الدنمارك (كوبنهاغن)', nameEn: 'Denmark', flag: '🇩🇰', lat: 55.6761, lng: 12.5683, method: CalculationMethod.muslim_world_league),
  CountryPrayerPreset(code: 'CH', nameAr: 'سويسرا (زيورخ)', nameEn: 'Switzerland', flag: '🇨🇭', lat: 47.3769, lng: 8.5417, method: CalculationMethod.muslim_world_league),
  CountryPrayerPreset(code: 'AT', nameAr: 'النمسا (فيينا)', nameEn: 'Austria', flag: '🇦🇹', lat: 48.2082, lng: 16.3738, method: CalculationMethod.muslim_world_league),
  CountryPrayerPreset(code: 'IE', nameAr: 'أيرلندا (دبلن)', nameEn: 'Ireland', flag: '🇮🇪', lat: 53.3498, lng: -6.2603, method: CalculationMethod.muslim_world_league),
  CountryPrayerPreset(code: 'PT', nameAr: 'البرتغال (لشبونة)', nameEn: 'Portugal', flag: '🇵🇹', lat: 38.7223, lng: -9.1393, method: CalculationMethod.muslim_world_league),
  CountryPrayerPreset(code: 'GR', nameAr: 'اليونان (أثينا)', nameEn: 'Greece', flag: '🇬🇷', lat: 37.9838, lng: 23.7275, method: CalculationMethod.muslim_world_league),
  CountryPrayerPreset(code: 'PL', nameAr: 'بولندا (وارسو)', nameEn: 'Poland', flag: '🇵🇱', lat: 52.2297, lng: 21.0122, method: CalculationMethod.muslim_world_league),
  CountryPrayerPreset(code: 'RU', nameAr: 'روسيا (موسكو)', nameEn: 'Russia', flag: '🇷🇺', lat: 55.7558, lng: 37.6173, method: CalculationMethod.muslim_world_league),

  // Americas
  CountryPrayerPreset(code: 'US_NY', nameAr: 'أمريكا (نيويورك)', nameEn: 'USA - New York', flag: '🇺🇸', lat: 40.7128, lng: -74.0060, method: CalculationMethod.north_america),
  CountryPrayerPreset(code: 'US_LA', nameAr: 'أمريكا (لوس أنجلوس)', nameEn: 'USA - Los Angeles', flag: '🇺🇸', lat: 34.0522, lng: -118.2437, method: CalculationMethod.north_america),
  CountryPrayerPreset(code: 'CA', nameAr: 'كندا (تورونتو)', nameEn: 'Canada', flag: '🇨🇦', lat: 43.6532, lng: -79.3832, method: CalculationMethod.north_america),
  CountryPrayerPreset(code: 'MX', nameAr: 'المكسيك', nameEn: 'Mexico', flag: '🇲🇽', lat: 19.4326, lng: -99.1332, method: CalculationMethod.north_america),
  CountryPrayerPreset(code: 'BR', nameAr: 'البرازيل (ساو باولو)', nameEn: 'Brazil', flag: '🇧🇷', lat: -23.5505, lng: -46.6333, method: CalculationMethod.muslim_world_league),
  CountryPrayerPreset(code: 'AR', nameAr: 'الأرجنتين (بوينس آيرس)', nameEn: 'Argentina', flag: '🇦🇷', lat: -34.6037, lng: -58.3816, method: CalculationMethod.muslim_world_league),

  // Asia & Oceania & Africa
  CountryPrayerPreset(code: 'SG', nameAr: 'سنغافورة', nameEn: 'Singapore', flag: '🇸🇬', lat: 1.3521, lng: 103.8198, method: CalculationMethod.singapore),
  CountryPrayerPreset(code: 'JP', nameAr: 'اليابان (طوكيو)', nameEn: 'Japan', flag: '🇯🇵', lat: 35.6762, lng: 139.6503, method: CalculationMethod.muslim_world_league),
  CountryPrayerPreset(code: 'KR', nameAr: 'كوريا الجنوبية (سيول)', nameEn: 'South Korea', flag: '🇰🇷', lat: 37.5665, lng: 126.9780, method: CalculationMethod.muslim_world_league),
  CountryPrayerPreset(code: 'CN', nameAr: 'الصين (بكين)', nameEn: 'China', flag: '🇨🇳', lat: 39.9042, lng: 116.4074, method: CalculationMethod.muslim_world_league),
  CountryPrayerPreset(code: 'TH', nameAr: 'تايلاند (بانكوك)', nameEn: 'Thailand', flag: '🇹🇭', lat: 13.7563, lng: 100.5018, method: CalculationMethod.singapore),
  CountryPrayerPreset(code: 'PH', nameAr: 'الفلبين (مانيلا)', nameEn: 'Philippines', flag: '🇵🇭', lat: 14.5995, lng: 120.9842, method: CalculationMethod.singapore),
  CountryPrayerPreset(code: 'AU', nameAr: 'أستراليا (سيدني)', nameEn: 'Australia', flag: '🇦🇺', lat: -33.8688, lng: 151.2093, method: CalculationMethod.muslim_world_league),
  CountryPrayerPreset(code: 'NZ', nameAr: 'نيوزيلندا (أوكلاند)', nameEn: 'New Zealand', flag: '🇳🇿', lat: -36.8485, lng: 174.7633, method: CalculationMethod.muslim_world_league),
  CountryPrayerPreset(code: 'ZA', nameAr: 'جنوب أفريقيا (كيب تاون)', nameEn: 'South Africa', flag: '🇿🇦', lat: -33.9249, lng: 18.4241, method: CalculationMethod.egyptian),
  CountryPrayerPreset(code: 'KE', nameAr: 'كينيا (نيروبي)', nameEn: 'Kenya', flag: '🇰🇪', lat: -1.2921, lng: 36.8219, method: CalculationMethod.egyptian),
  CountryPrayerPreset(code: 'ET', nameAr: 'إثيوبيا (أديس أبابا)', nameEn: 'Ethiopia', flag: '🇪🇹', lat: 9.0320, lng: 38.7469, method: CalculationMethod.egyptian),
];
