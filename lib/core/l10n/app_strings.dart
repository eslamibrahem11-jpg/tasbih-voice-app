import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AppLanguage {
  ar('ar', 'العربية', '🇪🇬', true),
  en('en', 'English', '🇬🇧', false),
  fr('fr', 'Français', '🇫🇷', false),
  tr('tr', 'Türkçe', '🇹🇷', false),
  id('id', 'Bahasa Indonesia', '🇮🇩', false),
  ur('ur', 'اردو', '🇵🇰', true),
  es('es', 'Español', '🇪🇸', false);

  final String code;
  final String nativeName;
  final String flag;
  final bool isRtl;

  const AppLanguage(this.code, this.nativeName, this.flag, this.isRtl);

  Locale get locale => Locale(code);
}

class LanguageController extends StateNotifier<AppLanguage> {
  LanguageController() : super(AppLanguage.ar) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('app_language_code');
    if (saved != null) {
      final found = AppLanguage.values.where((l) => l.code == saved);
      if (found.isNotEmpty) state = found.first;
    }
  }

  Future<void> setLanguage(AppLanguage lang) async {
    state = lang;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('app_language_code', lang.code);
  }
}

final languageProvider =
    StateNotifierProvider<LanguageController, AppLanguage>(
  (ref) => LanguageController(),
);

class S {
  static const Map<String, Map<String, String>> _dict = {
    'tab_tasbih': {
      'ar': 'التسبيح', 'en': 'Tasbih', 'fr': 'Tasbih', 'tr': 'Tesbih',
      'id': 'Tasbih', 'ur': 'تسبیح', 'es': 'Tasbih',
    },
    'tab_adhkar': {
      'ar': 'الأذكار', 'en': 'Adhkar', 'fr': 'Adhkar', 'tr': 'Zikirler',
      'id': 'Dzikir', 'ur': 'اذکار', 'es': 'Adhkar',
    },
    'tab_prayer': {
      'ar': 'المواقيت', 'en': 'Prayers', 'fr': 'Prières', 'tr': 'Vakitler',
      'id': 'Sholat', 'ur': 'اوقات', 'es': 'Oraciones',
    },
    'tab_qibla': {
      'ar': 'القبلة', 'en': 'Qibla', 'fr': 'Qibla', 'tr': 'Kıble',
      'id': 'Kiblat', 'ur': 'قبلہ', 'es': 'Qibla',
    },
    'tab_board': {
      'ar': 'المتصدرين', 'en': 'Ranks', 'fr': 'Classement', 'tr': 'Sıralama',
      'id': 'Peringkat', 'ur': 'درجہ بندی', 'es': 'Ranking',
    },
    'today_total': {
      'ar': 'مجموع اليوم:', 'en': 'Today:', 'fr': "Aujourd'hui :", 'tr': 'Bugün:',
      'id': 'Hari ini:', 'ur': 'آج کا مجموعہ:', 'es': 'Hoy:',
    },
    'target_33': {
      'ar': 'الهدف: 33', 'en': 'Target: 33', 'fr': 'Objectif : 33', 'tr': 'Hedef: 33',
      'id': 'Target: 33', 'ur': 'ہدف: 33', 'es': 'Meta: 33',
    },
    'start_voice': {
      'ar': 'ابدأ التسبيح بالصوت', 'en': 'Start Voice Tasbih', 'fr': 'Démarrer le Tasbih vocal',
      'tr': 'Sesli Tesbihi Başlat', 'id': 'Mulai Tasbih Suara', 'ur': 'آواز سے تسبیح شروع کریں',
      'es': 'Iniciar Tasbih por Voz',
    },
    'stop_voice': {
      'ar': 'إيقاف الاستماع', 'en': 'Stop Listening', 'fr': "Arrêter l'écoute",
      'tr': 'Dinlemeyi Durdur', 'id': 'Hentikan', 'ur': 'سننا بند کریں',
      'es': 'Detener Escucha',
    },
    'custom_dhikr': {
      'ar': 'ذكر مخصص', 'en': 'Custom Dhikr', 'fr': 'Dhikr perso', 'tr': 'Özel Zikir',
      'id': 'Dzikir Khusus', 'ur': 'ذاتی ذکر', 'es': 'Dhikr Propio',
    },
    'next_prayer': {
      'ar': 'الصلاة القادمة', 'en': 'Next Prayer', 'fr': 'Prochaine prière',
      'tr': 'Sonraki Vakit', 'id': 'Sholat Berikutnya', 'ur': 'اگلی نماز',
      'es': 'Próxima Oración',
    },
    'language_label': {
      'ar': 'لغة الواجهة', 'en': 'App Language', 'fr': "Langue de l'app",
      'tr': 'Uygulama Dili', 'id': 'Bahasa Aplikasi', 'ur': 'ایپ کی زبان',
      'es': 'Idioma de la App',
    },
    'choose_language': {
      'ar': 'اختر لغة التطبيق', 'en': 'Choose App Language', 'fr': 'Choisir la langue',
      'tr': 'Uygulama Dilini Seçin', 'id': 'Pilih Bahasa', 'ur': 'ایپ کی زبان منتخب کریں',
      'es': 'Elige el Idioma',
    },
    'leaderboard_title': {
      'ar': 'لوحة المتصدرين', 'en': 'Leaderboard', 'fr': 'Classement',
      'tr': 'Liderlik Tablosu', 'id': 'Papan Peringkat', 'ur': 'لیڈر بورڈ',
      'es': 'Tabla de Líderes',
    },
    'friends_only': {
      'ar': 'الأصدقاء فقط', 'en': 'Friends Only', 'fr': 'Amis uniquement',
      'tr': 'Sadece Arkadaşlar', 'id': 'Teman Saja', 'ur': 'صرف دوست',
      'es': 'Solo Amigos',
    },
    'global_all': {
      'ar': 'الكل', 'en': 'Global', 'fr': 'Tous', 'tr': 'Tümü',
      'id': 'Semua', 'ur': 'سب', 'es': 'Todos',
    },
    'add_friend': {
      'ar': 'إضافة صديق', 'en': 'Add Friend', 'fr': 'Ajouter', 'tr': 'Arkadaş Ekle',
      'id': 'Tambah Teman', 'ur': 'دوست شامل کریں', 'es': 'Añadir Amigo',
    },
    'period_daily': {
      'ar': 'اليوم', 'en': 'Today', 'fr': 'Jour', 'tr': 'Gün',
      'id': 'Hari', 'ur': 'آج', 'es': 'Hoy',
    },
    'period_weekly': {
      'ar': 'الأسبوع', 'en': 'Week', 'fr': 'Semaine', 'tr': 'Hafta',
      'id': 'Minggu', 'ur': 'ہفتہ', 'es': 'Semana',
    },
    'period_monthly': {
      'ar': 'الشهر', 'en': 'Month', 'fr': 'Mois', 'tr': 'Ay',
      'id': 'Bulan', 'ur': 'مہینہ', 'es': 'Mes',
    },
    'prayer_title': {
      'ar': 'مواقيت الصلاة', 'en': 'Prayer Times', 'fr': 'Horaires de prière',
      'tr': 'Namaz Vakitleri', 'id': 'Jadwal Sholat', 'ur': 'اوقاتِ نماز',
      'es': 'Horarios de Oración',
    },
    'qibla_title': {
      'ar': 'اتجاه القبلة', 'en': 'Qibla Direction', 'fr': 'Direction de la Qibla',
      'tr': 'Kıble Yönü', 'id': 'Arah Kiblat', 'ur': 'سمتِ قبلہ',
      'es': 'Dirección de la Qibla',
    },
    'adhkar_title': {
      'ar': 'أذكار الصباح والمساء', 'en': 'Morning & Evening Adhkar',
      'fr': 'Adhkar Matin & Soir', 'tr': 'Sabah ve Akşam Zikirleri',
      'id': 'Dzikir Pagi & Petang', 'ur': 'صبح و شام کے اذکار',
      'es': 'Adhkar Mañana y Tarde',
    },
    'adhkar_morning': {
      'ar': 'أذكار الصباح', 'en': 'Morning Adhkar', 'fr': 'Adhkar du Matin',
      'tr': 'Sabah Zikirleri', 'id': 'Dzikir Pagi', 'ur': 'صبح کے اذکار', 'es': 'Adhkar Mañana',
    },
    'adhkar_evening': {
      'ar': 'أذكار المساء', 'en': 'Evening Adhkar', 'fr': 'Adhkar du Soir',
      'tr': 'Akşam Zikirleri', 'id': 'Dzikir Petang', 'ur': 'شام کے اذکار', 'es': 'Adhkar Tarde',
    },
    'done_badge': {
      'ar': 'تم ✓', 'en': 'Done ✓', 'fr': 'Fait ✓', 'tr': 'Tamam ✓',
      'id': 'Selesai ✓', 'ur': 'مکمل ✓', 'es': 'Hecho ✓',
    },
    'fajr': {'ar': 'الفجر', 'en': 'Fajr', 'fr': 'Fajr', 'tr': 'İmsak', 'id': 'Subuh', 'ur': 'فجر', 'es': 'Fajr'},
    'sunrise': {'ar': 'الشروق', 'en': 'Sunrise', 'fr': 'Lever du soleil', 'tr': 'Güneş', 'id': 'Terbit', 'ur': 'طلوع آفتاب', 'es': 'Amanecer'},
    'dhuhr': {'ar': 'الظهر', 'en': 'Dhuhr', 'fr': 'Dhuhr', 'tr': 'Öğle', 'id': 'Dzuhur', 'ur': 'ظہر', 'es': 'Dhuhr'},
    'asr': {'ar': 'العصر', 'en': 'Asr', 'fr': 'Asr', 'tr': 'İkindi', 'id': 'Ashar', 'ur': 'عصر', 'es': 'Asr'},
    'maghrib': {'ar': 'المغرب', 'en': 'Maghrib', 'fr': 'Maghrib', 'tr': 'Akşam', 'id': 'Maghrib', 'ur': 'مغرب', 'es': 'Maghrib'},
    'isha': {'ar': 'العشاء', 'en': 'Isha', 'fr': 'Isha', 'tr': 'Yatsı', 'id': 'Isya', 'ur': 'عشاء', 'es': 'Isha'},
    'qibla_kaaba': {
      'ar': 'الكعبة المشرفة', 'en': 'Holy Kaaba', 'fr': 'Sainte Kaaba',
      'tr': 'Kâbe-i Muazzama', 'id': 'Ka’bah', 'ur': 'خانہ کعبہ', 'es': 'Sagrada Kaaba',
    },
    'qibla_aligned': {
      'ar': 'أنت الآن في اتجاه القبلة تماماً ✨', 'en': 'You are facing the Qibla ✨',
      'fr': 'Vous faites face à la Qibla ✨', 'tr': 'Kıble yönündesiniz ✨',
      'id': 'Anda menghadap Kiblat ✨', 'ur': 'آپ قبلہ رخ ہیں ✨', 'es': 'Estás mirando hacia la Qibla ✨',
    },
    'qibla_enable': {
      'ar': 'تفعيل البوصلة الحية', 'en': 'Enable Live Compass', 'fr': 'Activer la boussole',
      'tr': 'Canlı Pusulayı Aç', 'id': 'Aktifkan Kompas', 'ur': 'لائیو کمپاس چلائیں', 'es': 'Activar Brújula',
    },
    'qibla_tip': {
      'ar': 'ملاحظة: على الآيفون والآيباد اضغط «تفعيل البوصلة الحية» وأمسك الجهاز أفقياً.',
      'en': 'Tip: Tap «Enable Live Compass» and hold your device flat.',
      'fr': 'Astuce : Appuyez sur «Activer la boussole» et tenez votre appareil à plat.',
      'tr': 'İpucu: «Canlı Pusulayı Aç»a dokunun ve cihazı yatay tutun.',
      'id': 'Tips: Ketuk «Aktifkan Kompas» dan pegang perangkat secara datar.',
      'ur': 'نوٹ: لائیو کمپاس پر ٹیپ کریں اور موبائل کو سیدھا رکھیں۔',
      'es': 'Consejo: Pulsa «Activar Brújula» y mantén el dispositivo plano.',
    },
    'invite_code': {
      'ar': 'رمز الدعوة الخاص بك', 'en': 'Your Invite Code', 'fr': 'Votre code d’invitation',
      'tr': 'Davet Kodunuz', 'id': 'Kode Undangan Anda', 'ur': 'آپ کا دعوتی کوڈ', 'es': 'Tu Código de Invitación',
    },
    'friend_requests': {
      'ar': 'طلبات الصداقة', 'en': 'Friend Requests', 'fr': 'Demandes d’amis',
      'tr': 'Arkadaşlık İstekleri', 'id': 'Permintaan Pertemanan', 'ur': 'دوستی کی درخواستیں', 'es': 'Solicitudes de Amistad',
    },
    'no_requests': {
      'ar': 'لا توجد طلبات صداقة معلّقة حالياً.', 'en': 'No pending friend requests.',
      'fr': 'Aucune demande en attente.', 'tr': 'Bekleyen istek yok.',
      'id': 'Tidak ada permintaan tertunda.', 'ur': 'کوئی زیر التوا درخواست نہیں۔', 'es': 'No hay solicitudes pendientes.',
    },
    'anon_mode': {
      'ar': 'الوضع الخفي في الترتيب', 'en': 'Anonymous Mode', 'fr': 'Mode Anonyme',
      'tr': 'Gizli Mod', 'id': 'Mode Anonim', 'ur': 'خفیہ موڈ', 'es': 'Modo Anónimo',
    },
    'anon_active': {
      'ar': 'الوضع الخفي مُفعّل', 'en': 'Anonymous Mode Active', 'fr': 'Mode Anonyme Actif',
      'tr': 'Gizli Mod Aktif', 'id': 'Mode Anonim Aktif', 'ur': 'خفیہ موڈ فعال ہے', 'es': 'Modo Anónimo Activo',
    },
    'sign_out': {
      'ar': 'تسجيل الخروج', 'en': 'Sign Out', 'fr': 'Déconnexion',
      'tr': 'Çıkış Yap', 'id': 'Keluar', 'ur': 'سائن آؤٹ', 'es': 'Cerrar Sesión',
    },
    'tab_quran': {
      'ar': 'القرآن', 'en': 'Quran', 'fr': 'Coran', 'tr': 'Kur’an',
      'id': 'Al-Qur’an', 'ur': 'قرآن', 'es': 'Corán',
    },
    'quran_title': {
      'ar': 'القرآن الكريم', 'en': 'The Holy Quran', 'fr': 'Le Saint Coran',
      'tr': 'Kur’an-ı Kerim', 'id': 'Al-Qur’an Al-Karim', 'ur': 'قرآن کریم', 'es': 'El Sagrado Corán',
    },
  };

  static String tr(AppLanguage lang, String key) {
    return _dict[key]?[lang.code] ?? _dict[key]?['ar'] ?? key;
  }
}

void showLanguagePickerSheet(BuildContext context, WidgetRef ref) {
  showModalBottomSheet(
    context: context,
    showDragHandle: true,
    builder: (ctx) => Consumer(
      builder: (ctx, ref, _) {
        final active = ref.watch(languageProvider);
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                S.tr(active, 'choose_language'),
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 12),
              ...AppLanguage.values.map((lang) {
                final selected = lang == active;
                return ListTile(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  leading: Text(lang.flag, style: const TextStyle(fontSize: 24)),
                  title: Text(
                    lang.nativeName,
                    style: TextStyle(
                      fontWeight: selected ? FontWeight.bold : FontWeight.w500,
                    ),
                  ),
                  trailing: selected
                      ? Icon(
                          Icons.check_circle_rounded,
                          color: Theme.of(context).colorScheme.primary,
                        )
                      : null,
                  onTap: () {
                    ref.read(languageProvider.notifier).setLanguage(lang);
                    Navigator.pop(ctx);
                  },
                );
              }),
            ],
          ),
        );
      },
    ),
  );
}
