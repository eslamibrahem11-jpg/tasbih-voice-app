import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/config/supabase_config.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter/foundation.dart';
import 'dart:convert';
import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:speech_to_text/speech_to_text.dart';
import '../../../core/services/chime_service.dart';
import '../../../core/services/haptic_service.dart';
import '../../../core/services/notification_service.dart';
import '../../../core/utils/arabic_normalizer.dart';
import '../../scoreboard/data/scoreboard_repo.dart';
import '../data/dhikr_presets.dart';

class TasbihState {
  final List<DhikrPreset> presets;
  final DhikrPreset activeDhikr;
  final int count;
  final int target;
  final int todayTotal;
  final bool isListening;
  final bool vibrationEnabled;
  final bool notificationsEnabled;
  final String lastTranscript;
  final String? statusMessage;
  final bool justHitMilestone;

  const TasbihState({
    this.presets = kDefaultDhikrPresets,
    required this.activeDhikr,
    this.count = 0,
    this.target = 33,
    this.todayTotal = 0,
    this.isListening = false,
    this.vibrationEnabled = true,
    this.notificationsEnabled = true,
    this.lastTranscript = '',
    this.statusMessage,
    this.justHitMilestone = false,
  });

  double get progress => target == 0 ? 0 : (count % target) / target;
  int get completedCycles => target == 0 ? 0 : count ~/ target;

  TasbihState copyWith({
    List<DhikrPreset>? presets,
    DhikrPreset? activeDhikr,
    int? count,
    int? target,
    int? todayTotal,
    bool? isListening,
    bool? vibrationEnabled,
    bool? notificationsEnabled,
    String? lastTranscript,
    String? statusMessage,
    bool? justHitMilestone,
  }) {
    return TasbihState(
      presets: presets ?? this.presets,
      activeDhikr: activeDhikr ?? this.activeDhikr,
      count: count ?? this.count,
      target: target ?? this.target,
      todayTotal: todayTotal ?? this.todayTotal,
      isListening: isListening ?? this.isListening,
      vibrationEnabled: vibrationEnabled ?? this.vibrationEnabled,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      lastTranscript: lastTranscript ?? this.lastTranscript,
      statusMessage: statusMessage,
      justHitMilestone: justHitMilestone ?? this.justHitMilestone,
    );
  }
}

class TasbihController extends StateNotifier<TasbihState> with WidgetsBindingObserver {
  SpeechToText _speech = SpeechToText();
  final ScoreboardRepository _scoreboardRepo;
  final Ref _ref;

  bool _speechReady = false;
  bool _userWantsListening = false;
  int _countedInCurrentUtterance = 0;
  DateTime _lastIncrementAt = DateTime.fromMillisecondsSinceEpoch(0);
  Timer? _restartTimer;

  TasbihController(this._scoreboardRepo, this._ref)
      : super(TasbihState(activeDhikr: kDefaultDhikrPresets.first)) {
    WidgetsBinding.instance.addObserver(this);
    _loadSavedTotal();
    _warmUpSpeech();
    _listenAuthChanges();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState appState) {
    if (appState == AppLifecycleState.paused ||
        appState == AppLifecycleState.inactive ||
        appState == AppLifecycleState.hidden) {
      if (_userWantsListening || state.isListening) {
        _resetSpeechSession();
      }
    }
  }

  Future<void> _resetSpeechSession() async {
    _userWantsListening = false;
    _restartTimer?.cancel();
    try {
      await _speech.cancel();
    } catch (_) {}
    _speech = SpeechToText();
    _speechReady = false;
    state = state.copyWith(
      isListening: false,
      statusMessage: 'تم إيقاف المايك مؤقتاً — اضغط ابدأ للمتابعة',
    );
  }

  Future<void> _warmUpSpeech() async {
    try {
      _speechReady = await _speech.initialize(
        onStatus: _handleSpeechStatus,
        onError: (err) {
          state = state.copyWith(statusMessage: 'حالة المايك: ${err.errorMsg}');
          if (err.errorMsg == 'aborted' || err.errorMsg == 'not-allowed') {
            _userWantsListening = false;
            state = state.copyWith(
              isListening: false,
              statusMessage: 'توقّف المايك (${err.errorMsg}) — تأكد من تفعيل الإملاء (Dictation) في إعدادات الجهاز وعدم استخدام المايك في تطبيق آخر، ثم اضغط ابدأ.',
            );
          } else if (_userWantsListening && !kIsWeb) {
            _scheduleRestart();
          }
        },
      );
    } catch (_) {}
  }


  void _listenAuthChanges() {
    if (!SupabaseConfig.isConfigured) return;
    syncTodayFromCloud();
    Supabase.instance.client.auth.onAuthStateChange.listen((_) {
      syncTodayFromCloud();
    });
  }

  Future<void> syncTodayFromCloud() async {
    if (!SupabaseConfig.isConfigured) return;
    final client = Supabase.instance.client;
    final user = client.auth.currentUser;
    if (user == null) return;
    try {
      final now = DateTime.now().toUtc();
      final dayStart =
          DateTime.utc(now.year, now.month, now.day).toIso8601String();
      final rows = await client
          .from('tasbih_logs')
          .select('count')
          .eq('user_id', user.id)
          .gte('created_at', dayStart) as List<dynamic>;
      var cloudTotal = 0;
      for (final row in rows) {
        cloudTotal += ((row as Map<String, dynamic>)['count'] as num).toInt();
      }
      if (cloudTotal > state.todayTotal) {
        state = state.copyWith(todayTotal: cloudTotal);
        await _saveTodayTotal(cloudTotal);
      }
    } catch (_) {}
  }

  Future<void> _loadSavedTotal() async {
    final prefs = await SharedPreferences.getInstance();
    final savedDate = prefs.getString('tasbih_date');
    final todayKey = DateTime.now().toIso8601String().substring(0, 10);
    if (savedDate == todayKey) {
      state = state.copyWith(todayTotal: prefs.getInt('tasbih_today') ?? 0);
    } else {
      await prefs.setString('tasbih_date', todayKey);
      await prefs.setInt('tasbih_today', 0);
    }
    await _loadCustomDhikr(prefs);
  }

  Future<void> _loadCustomDhikr(SharedPreferences prefs) async {
    final raw = prefs.getString('custom_dhikr_list');
    if (raw == null || raw.isEmpty) return;
    final decoded = jsonDecode(raw) as List<dynamic>;
    final custom = decoded.map((e) {
      final m = e as Map<String, dynamic>;
      final title = m['title'] as String;
      return DhikrPreset(
        id: m['id'] as String,
        title: title,
        subtitle: 'ذكر مخصص',
        defaultTarget: m['target'] as int,
        voiceVariants: [title, title.replaceAll(' ', '')],
      );
    }).toList();
    state = state.copyWith(presets: [...kDefaultDhikrPresets, ...custom]);
  }

  Future<void> addCustomDhikr(String title, int target) async {
    final clean = title.trim();
    if (clean.isEmpty) return;
    final preset = DhikrPreset(
      id: 'custom_${DateTime.now().millisecondsSinceEpoch}',
      title: clean,
      subtitle: 'ذكر مخصص',
      defaultTarget: target,
      voiceVariants: [clean, clean.replaceAll(' ', '')],
    );
    final updated = [...state.presets, preset];
    state = state.copyWith(
      presets: updated,
      activeDhikr: preset,
      count: 0,
      target: target,
      justHitMilestone: false,
    );
    final prefs = await SharedPreferences.getInstance();
    final customOnly = updated
        .where((p) => p.id.startsWith('custom_'))
        .map((p) => {'id': p.id, 'title': p.title, 'target': p.defaultTarget})
        .toList();
    await prefs.setString('custom_dhikr_list', jsonEncode(customOnly));
  }


  Future<void> _saveTodayTotal(int total) async {
    final prefs = await SharedPreferences.getInstance();
    final todayKey = DateTime.now().toIso8601String().substring(0, 10);
    await prefs.setString('tasbih_date', todayKey);
    await prefs.setInt('tasbih_today', total);
  }

  void selectDhikr(DhikrPreset preset) {
    _countedInCurrentUtterance = 0;
    state = state.copyWith(
      activeDhikr: preset,
      count: 0,
      target: preset.defaultTarget,
      lastTranscript: '',
      justHitMilestone: false,
    );
  }

  void setTarget(int newTarget) {
    state = state.copyWith(target: newTarget, justHitMilestone: false);
  }

  void toggleVibration() {
    state = state.copyWith(vibrationEnabled: !state.vibrationEnabled);
  }

  void toggleNotifications() {
    state = state.copyWith(notificationsEnabled: !state.notificationsEnabled);
  }

  void resetCurrent() {
    _countedInCurrentUtterance = 0;
    state = state.copyWith(count: 0, justHitMilestone: false);
  }

  Future<void> incrementBy(int delta) async {
    ChimeService.unlock();
    if (delta <= 0) return;

    final now = DateTime.now();
    if (now.difference(_lastIncrementAt).inMilliseconds < 250) return;
    _lastIncrementAt = now;

    final prevCount = state.count;
    final nextCount = prevCount + delta;
    final nextToday = state.todayTotal + delta;

    final hitMilestone = state.target > 0 &&
        (nextCount ~/ state.target) > (prevCount ~/ state.target);

    state = state.copyWith(
      count: nextCount,
      todayTotal: nextToday,
      justHitMilestone: hitMilestone,
    );

    await _saveTodayTotal(nextToday);
    unawaited(_scoreboardRepo
        .recordTasbih(dhikrId: state.activeDhikr.id, delta: delta)
        .then((_) {
      _ref.read(scoreboardRefreshProvider.notifier).state++;
    }));

    if (hitMilestone) {
      if (state.vibrationEnabled) {
        await HapticService.onMilestoneReached();
      }
      if (state.notificationsEnabled) {
        ChimeService.playMilestone();
        await NotificationService.showMilestoneNotification(
          dhikrTitle: state.activeDhikr.title,
          count: nextCount,
        );
      }
    } else if (state.vibrationEnabled) {
      await HapticService.onSingleTasbih();
    }
  }

  Future<void> toggleVoiceListening() async {
    ChimeService.unlock();
    if (_userWantsListening) {
      await stopListening();
    } else {
      await startListening();
    }
  }

  Future<void> startListening() async {
    if (!_speechReady) {
      _speechReady = await _speech.initialize(
        onStatus: _handleSpeechStatus,
        onError: (err) {
          state = state.copyWith(statusMessage: 'خطأ في المايك: ${err.errorMsg}');
          if (err.errorMsg == 'aborted' || err.errorMsg == 'not-allowed') {
            _userWantsListening = false;
            state = state.copyWith(
              isListening: false,
              statusMessage: 'توقّف المايك (${err.errorMsg}) — تأكد من تفعيل الإملاء (Dictation) في إعدادات الجهاز وعدم استخدام المايك في تطبيق آخر، ثم اضغط ابدأ.',
            );
          } else if (_userWantsListening && !kIsWeb) {
            _scheduleRestart();
          }
        },
      );
    }

    if (!_speechReady) {
      state = state.copyWith(
        isListening: false,
        statusMessage: 'تأكد من تفعيل صلاحية المايكروفون والتعرف على الصوت',
      );
      return;
    }

    _userWantsListening = true;
    _countedInCurrentUtterance = 0;
    state = state.copyWith(
      isListening: true,
      statusMessage: 'جاري الاستماع... سبّح بصوتك',
    );
    await _beginSession();
  }

  Future<void> _beginSession() async {
    _countedInCurrentUtterance = 0;
    String localeId = kIsWeb ? 'ar-EG' : 'ar_EG';

    if (!kIsWeb) {
      try {
        final locales = await _speech.locales();
        final hasEg = locales.any((l) => l.localeId.toLowerCase() == 'ar_eg');
        if (!hasEg) {
          final anyAr = locales.where((l) => l.localeId.toLowerCase().startsWith('ar'));
          if (anyAr.isNotEmpty) localeId = anyAr.first.localeId;
        }
      } catch (_) {}
    }

    await _speech.listen(
      localeId: localeId,
      listenOptions: SpeechListenOptions(
        listenMode: ListenMode.dictation,
        partialResults: true,
        cancelOnError: false,
      ),
      listenFor: const Duration(minutes: 5),
      pauseFor: const Duration(seconds: 30),
      onResult: (result) {
        final words = result.recognizedWords;
        state = state.copyWith(lastTranscript: words);

        final matchedTotal = ArabicNormalizer.countOccurrences(
          words,
          state.activeDhikr.voiceVariants,
        );

        if (matchedTotal > _countedInCurrentUtterance) {
          final delta = matchedTotal - _countedInCurrentUtterance;
          _countedInCurrentUtterance = matchedTotal;
          incrementBy(delta);
        }

        if (result.finalResult) {
          _countedInCurrentUtterance = 0;
        }
      },
    );
  }

  void _handleSpeechStatus(String status) {
    if ((status == 'done' || status == 'notListening') && _userWantsListening && !kIsWeb) {
      _scheduleRestart();
    }
  }

  void _scheduleRestart() {
    _restartTimer?.cancel();
    _restartTimer = Timer(const Duration(milliseconds: 350), () {
      if (_userWantsListening && !_speech.isListening) {
        _beginSession();
      }
    });
  }

  Future<void> stopListening() async {
    _userWantsListening = false;
    _restartTimer?.cancel();
    try {
      await _speech.cancel();
    } catch (_) {}
    if (kIsWeb) {
      _speech = SpeechToText();
      _speechReady = false;
    }
    state = state.copyWith(
      isListening: false,
      statusMessage: null,
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _restartTimer?.cancel();
    _speech.cancel();
    super.dispose();
  }
}

final tasbihControllerProvider =
    StateNotifierProvider<TasbihController, TasbihState>((ref) {
  final repo = ref.watch(scoreboardRepoProvider);
  return TasbihController(repo, ref);
});
