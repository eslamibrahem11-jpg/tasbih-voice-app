import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/config/supabase_config.dart';
import '../../../core/services/background_voice_service.dart';
import '../../../core/services/chime_service.dart';
import '../../../core/services/haptic_service.dart';
import '../../../core/services/notification_service.dart';
import '../../../core/utils/arabic_normalizer.dart';
import '../../scoreboard/data/scoreboard_repo.dart';
import '../data/dhikr_presets.dart';

class TasbihState {
  final List<DhikrPreset> presets;
  final DhikrPreset activeDhikr;
  final Map<String, int> countsByDhikr;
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
    this.countsByDhikr = const {},
    this.target = 33,
    this.todayTotal = 0,
    this.isListening = false,
    this.vibrationEnabled = true,
    this.notificationsEnabled = true,
    this.lastTranscript = '',
    this.statusMessage,
    this.justHitMilestone = false,
  });

  int get count => countsByDhikr[activeDhikr.id] ?? 0;
  double get progress => target == 0 ? 0 : (count % target) / target;
  int get completedCycles => target == 0 ? 0 : count ~/ target;

  TasbihState copyWith({
    List<DhikrPreset>? presets,
    DhikrPreset? activeDhikr,
    Map<String, int>? countsByDhikr,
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
      countsByDhikr: countsByDhikr ?? this.countsByDhikr,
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

class TasbihController extends StateNotifier<TasbihState>
    with WidgetsBindingObserver {
  SpeechToText _speech = SpeechToText();
  final ScoreboardRepository _scoreboardRepo;
  final Ref _ref;

  bool _speechReady = false;
  bool _userWantsListening = false;
  final Map<String, int> _countedPerDhikrInUtterance = {};
  Timer? _restartTimer;
  Timer? _watchdogTimer;
  Timer? _androidZombieWatchdog;
  DateTime _lastSpeechActivityAt = DateTime.now();

  TasbihController(this._scoreboardRepo, this._ref)
      : super(TasbihState(activeDhikr: kDefaultDhikrPresets.first)) {
    WidgetsBinding.instance.addObserver(this);
    _loadSavedTotal();
    _warmUpSpeech();
    _listenAuthChanges();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState appState) {
    if (!kIsWeb) return; // Mobile keeps listening in background!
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
    _watchdogTimer?.cancel();
    _countedPerDhikrInUtterance.clear();
    unawaited(BackgroundVoiceService.stop());
    try {
      await _speech.cancel();
    } catch (_) {}
    _speech = SpeechToText();
    _speechReady = false;
    state = state.copyWith(
      isListening: false,
      statusMessage: 'تم إيقاف الميكروفون مؤقتاً — اضغط ابدأ للمتابعة',
    );
  }

  Future<void> _warmUpSpeech() async {
    try {
      _speechReady = await _speech.initialize(
        onStatus: _handleSpeechStatus,
        onError: _handleSpeechError,
      );
    } catch (_) {}
  }

  void _handleSpeechError(dynamic err) {
    // Auto-recover on mobile after transient notification/audio-focus interruptions
    if (!kIsWeb && _userWantsListening) {
      final msg = err.errorMsg.toLowerCase();
      if (!msg.contains('permission')) {
        _scheduleRestart();
        return;
      }
    }
    final msg = err.errorMsg.toString();
    if (msg == 'aborted' || msg == 'not-allowed') {
      _userWantsListening = false;
      state = state.copyWith(
        isListening: false,
        statusMessage:
            'توقّف الميكروفون ($msg) — يرجى التأكد من تفعيل الإملاء الصوتي ثم المحاولة مجدداً.',
      );
    } else if (_userWantsListening && !kIsWeb) {
      _scheduleRestart();
    }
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
          .select('dhikr_id, count')
          .eq('user_id', user.id)
          .gte('created_at', dayStart) as List<dynamic>;

      var cloudTotal = 0;
      final cloudMap = Map<String, int>.from(state.countsByDhikr);
      final perDhikrCloud = <String, int>{};

      for (final row in rows) {
        final m = row as Map<String, dynamic>;
        final id = (m['dhikr_id'] as String?) ?? 'subhanallah';
        final cnt = (m['count'] as num).toInt();
        cloudTotal += cnt;
        perDhikrCloud[id] = (perDhikrCloud[id] ?? 0) + cnt;
      }

      perDhikrCloud.forEach((id, cnt) {
        if (cnt > (cloudMap[id] ?? 0)) cloudMap[id] = cnt;
      });

      final mergedTotal =
          cloudTotal > state.todayTotal ? cloudTotal : state.todayTotal;
      state = state.copyWith(
        todayTotal: mergedTotal,
        countsByDhikr: cloudMap,
      );
      await _saveLocalState(mergedTotal, cloudMap);
    } catch (_) {}
  }

  Future<void> _loadSavedTotal() async {
    final prefs = await SharedPreferences.getInstance();
    final savedDate = prefs.getString('tasbih_date');
    final todayKey = DateTime.now().toIso8601String().substring(0, 10);
    if (savedDate == todayKey) {
      final total = prefs.getInt('tasbih_today') ?? 0;
      final mapRaw = prefs.getString('tasbih_counts_map');
      final map = <String, int>{};
      if (mapRaw != null && mapRaw.isNotEmpty) {
        final decoded = jsonDecode(mapRaw) as Map<String, dynamic>;
        decoded.forEach((k, v) => map[k] = (v as num).toInt());
      }
      state = state.copyWith(todayTotal: total, countsByDhikr: map);
    } else {
      await prefs.setString('tasbih_date', todayKey);
      await prefs.setInt('tasbih_today', 0);
      await prefs.remove('tasbih_counts_map');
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
        voiceVariants: _buildCustomVariants(title),
      );
    }).toList();
    state = state.copyWith(presets: [...kDefaultDhikrPresets, ...custom]);
  }

  Future<void> _saveLocalState(int total, Map<String, int> countsMap) async {
    final prefs = await SharedPreferences.getInstance();
    final todayKey = DateTime.now().toIso8601String().substring(0, 10);
    await prefs.setString('tasbih_date', todayKey);
    await prefs.setInt('tasbih_today', total);
    await prefs.setString('tasbih_counts_map', jsonEncode(countsMap));
  }

  Future<void> addCustomDhikr(String title, int target) async {
    final clean = title.trim();
    if (clean.isEmpty) return;
    final preset = DhikrPreset(
      id: 'custom_${DateTime.now().millisecondsSinceEpoch}',
      title: clean,
      subtitle: 'ذكر مخصص',
      defaultTarget: target,
      voiceVariants: _buildCustomVariants(clean),
    );
    final updated = [...state.presets, preset];
    state = state.copyWith(
      presets: updated,
      activeDhikr: preset,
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


  Future<void> deleteCustomDhikr(String id) async {
    if (!id.startsWith('custom_')) return;
    final updated = state.presets.where((p) => p.id != id).toList();
    final updatedCounts = Map<String, int>.from(state.countsByDhikr)..remove(id);
    final nextActive =
        state.activeDhikr.id == id ? kDefaultDhikrPresets.first : state.activeDhikr;

    state = state.copyWith(
      presets: updated,
      activeDhikr: nextActive,
      countsByDhikr: updatedCounts,
      justHitMilestone: false,
    );

    final prefs = await SharedPreferences.getInstance();
    final customOnly = updated
        .where((p) => p.id.startsWith('custom_'))
        .map((p) => {'id': p.id, 'title': p.title, 'target': p.defaultTarget})
        .toList();
    await prefs.setString('custom_dhikr_list', jsonEncode(customOnly));
    await _saveLocalState(state.todayTotal, updatedCounts);
  }

  void selectDhikr(DhikrPreset preset) {
    state = state.copyWith(
      activeDhikr: preset,
      target: 33,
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
    final nextEnabled = !state.notificationsEnabled;
    if (nextEnabled) { NotificationService.scheduleDailyReminders(); } else { NotificationService.cancelDailyReminders(); }
    state = state.copyWith(notificationsEnabled: !state.notificationsEnabled);
  }

  Future<void> resetCurrent() async {
    final updatedMap = Map<String, int>.from(state.countsByDhikr);
    updatedMap[state.activeDhikr.id] = 0;
    state = state.copyWith(
      countsByDhikr: updatedMap,
      justHitMilestone: false,
    );
    await _saveLocalState(state.todayTotal, updatedMap);
  }

  Future<void> resetAll() async {
    state = state.copyWith(
      countsByDhikr: const {},
      todayTotal: 0,
      justHitMilestone: false,
    );
    await _saveLocalState(0, const {});
  }

  Future<void> incrementBy(int delta, {DhikrPreset? forPreset}) async {
    ChimeService.unlock();
    if (delta <= 0) return;

    final preset = forPreset ?? state.activeDhikr;
    final prevCount = state.countsByDhikr[preset.id] ?? 0;
    final nextCount = prevCount + delta;
    final nextToday = state.todayTotal + delta;

    final updatedMap = Map<String, int>.from(state.countsByDhikr);
    updatedMap[preset.id] = nextCount;

    final activeTarget = 33;

    final hitMilestone = activeTarget > 0 &&
        (nextCount ~/ activeTarget) > (prevCount ~/ activeTarget);

    state = state.copyWith(
      activeDhikr: preset,
      target: activeTarget,
      countsByDhikr: updatedMap,
      todayTotal: nextToday,
      justHitMilestone: hitMilestone,
    );

    await _saveLocalState(nextToday, updatedMap);
    unawaited(BackgroundVoiceService.updateCount(nextToday));
    unawaited(_scoreboardRepo
        .recordTasbih(dhikrId: preset.id, delta: delta)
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
          dhikrTitle: preset.title,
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
        onError: _handleSpeechError,
      );
    }

    if (!_speechReady) {
      state = state.copyWith(
        isListening: false,
        statusMessage: 'يرجى تفعيل إذن الميكروفون والتعرف على الصوت',
      );
      return;
    }

    _userWantsListening = true;
    _countedPerDhikrInUtterance.clear();
    state = state.copyWith(
      isListening: true,
      statusMessage: 'جارٍ الاستماع لجميع الأذكار تلقائياً...',
    );
    await BackgroundVoiceService.start(todayTotal: state.todayTotal);
    await _beginSession();
    if (!kIsWeb) {
      _watchdogTimer?.cancel();
      _watchdogTimer = Timer.periodic(const Duration(seconds: 3), (_) async {
        if (!_userWantsListening) return;
        if (!_speech.isListening) {
          try {
            await _speech.cancel();
          } catch (_) {}
          if (!_speechReady) {
            await _warmUpSpeech();
          }
          if (_userWantsListening && _speechReady && !_speech.isListening) {
            await _beginSession();
          }
        }
      });
    }
  }

  Future<void> _beginSession() async {
    _lastSpeechActivityAt = DateTime.now();
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      _androidZombieWatchdog?.cancel();
      _androidZombieWatchdog = Timer.periodic(const Duration(seconds: 4), (_) async {
        if (!_userWantsListening) return;
        final idleSec = DateTime.now().difference(_lastSpeechActivityAt).inSeconds;
        if (!_speech.isListening || idleSec >= 9) {
          _lastSpeechActivityAt = DateTime.now();
          try { await _speech.cancel(); } catch (_) {}
          await Future.delayed(const Duration(milliseconds: 350));
          if (_userWantsListening) _beginSession();
        }
      });
    }
    _countedPerDhikrInUtterance.clear();
    String localeId = kIsWeb ? 'ar-EG' : 'ar_EG';

    if (!kIsWeb) {
      try {
        final locales = await _speech.locales();
        final hasEg = locales.any((l) => l.localeId.toLowerCase() == 'ar_eg');
        if (!hasEg) {
          final anyAr =
              locales.where((l) => l.localeId.toLowerCase().startsWith('ar'));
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
        _lastSpeechActivityAt = DateTime.now();
        state = state.copyWith(lastTranscript: words);

        // If user selected a custom dhikr, check it FIRST with smart fuzzy Arabic matching
        bool handledActiveCustom = false;
        if (state.activeDhikr.id.startsWith('custom_')) {
          final cp = state.activeDhikr;
          final matchedTotal = _countCustomMatches(words, cp);
          final alreadyCounted = _countedPerDhikrInUtterance[cp.id] ?? 0;
          if (matchedTotal > alreadyCounted) {
            final delta = matchedTotal - alreadyCounted;
            _countedPerDhikrInUtterance[cp.id] = matchedTotal;
            incrementBy(delta, forPreset: cp);
            handledActiveCustom = true;
          }
        }

        // Scan ALL dhikr presets simultaneously and route each to its own counter!
        if (!handledActiveCustom) {
          for (final preset in state.presets) {
            final matchedTotal = preset.id.startsWith('custom_')
                ? _countCustomMatches(words, preset)
                : ArabicNormalizer.countOccurrences(words, preset.voiceVariants);
            final alreadyCounted = _countedPerDhikrInUtterance[preset.id] ?? 0;
            if (matchedTotal > alreadyCounted) {
              final delta = matchedTotal - alreadyCounted;
              _countedPerDhikrInUtterance[preset.id] = matchedTotal;
              incrementBy(delta, forPreset: preset);
            }
          }
        }

        if (result.finalResult) {
          _countedPerDhikrInUtterance.clear();
        }
      },
    );
  }

  void _handleSpeechStatus(String status) {
    if ((status == 'done' || status == 'notListening') &&
        _userWantsListening &&
        !kIsWeb) {
      _scheduleRestart();
    }
  }

  void _scheduleRestart() {
    _restartTimer?.cancel();
    _watchdogTimer?.cancel();
    _restartTimer = Timer(const Duration(milliseconds: 950), () {
      if (_userWantsListening && !_speech.isListening) {
        _beginSession();
      }
    });
  }

  Future<void> stopListening() async {
    _userWantsListening = false;
    _androidZombieWatchdog?.cancel();
    _restartTimer?.cancel();
    _watchdogTimer?.cancel();
    _countedPerDhikrInUtterance.clear();
    unawaited(BackgroundVoiceService.stop());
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
    _watchdogTimer?.cancel();
    _speech.cancel();
    super.dispose();
  }
}

final tasbihControllerProvider =
    StateNotifierProvider<TasbihController, TasbihState>((ref) {
  final repo = ref.watch(scoreboardRepoProvider);
  return TasbihController(repo, ref);
});


String _normArCustom(String input) {
  return input
      .replaceAll(RegExp(r'[\u064B-\u065F\u0670\u0640]'), '')
      .replaceAll(RegExp(r'[أإآٱ]'), 'ا')
      .replaceAll('ة', 'ه')
      .replaceAll('ى', 'ي')
      .replaceAll('ؤ', 'و')
      .replaceAll('ئ', 'ي')
      .replaceAll(RegExp(r'[^\u0621-\u064A0-9a-zA-Z\s]'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim()
      .toLowerCase();
}

List<String> _buildCustomVariants(String raw) {
  final norm = _normArCustom(raw);
  final out = <String>{raw.trim(), norm, norm.replaceAll(' ', '')};
  final words = norm.split(' ').where((w) => w.isNotEmpty).toList();
  if (words.length >= 2) {
    out.add(words.join(' '));
  }
  return out.where((e) => e.isNotEmpty).toList();
}

bool _wordsSimilar(String a, String b) {
  if (a == b) return true;
  if (a.length >= 4 && b.length >= 4) {
    if (a.contains(b) || b.contains(a)) return true;
  }
  if ((a.length - b.length).abs() > 1 || a.length < 3 || b.length < 3) return false;
  int diff = 0, i = 0, j = 0;
  while (i < a.length && j < b.length) {
    if (a[i] == b[j]) {
      i++; j++;
    } else {
      diff++;
      if (diff > 1) return false;
      if (a.length > b.length) i++;
      else if (b.length > a.length) j++;
      else { i++; j++; }
    }
  }
  return diff <= 1;
}

int _countCustomMatches(String transcript, DhikrPreset preset) {
  final direct = ArabicNormalizer.countOccurrences(transcript, preset.voiceVariants);
  final tNorm = _normArCustom(transcript);
  final pNorm = _normArCustom(preset.title);
  if (tNorm.isEmpty || pNorm.isEmpty) return direct;
  final tWords = tNorm.split(' ').where((w) => w.isNotEmpty).toList();
  final pWords = pNorm.split(' ').where((w) => w.isNotEmpty).toList();
  if (pWords.isEmpty || tWords.isEmpty) return direct;

  int fuzzy = 0;
  if (pWords.length == 1) {
    for (final tw in tWords) {
      if (_wordsSimilar(tw, pWords[0])) fuzzy++;
    }
  } else {
    final needed = (pWords.length * 0.65).ceil().clamp(2, pWords.length);
    int idx = 0;
    while (idx <= tWords.length - needed) {
      final end = (idx + pWords.length + 1).clamp(0, tWords.length);
      final window = tWords.sublist(idx, end);
      int hits = 0;
      for (final pw in pWords) {
        if (window.any((tw) => _wordsSimilar(tw, pw))) hits++;
      }
      if (hits >= needed) {
        fuzzy++;
        idx += pWords.length;
      } else {
        idx++;
      }
    }
  }
  return fuzzy > direct ? fuzzy : direct;
}
