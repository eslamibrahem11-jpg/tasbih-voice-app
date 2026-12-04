import '../../scoreboard/ui/scoreboard_screen.dart';
import '../../auth/logic/auth_service.dart';
import '../../../core/l10n/app_strings.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/config/supabase_config.dart';
import '../../../core/theme/app_theme.dart';
import '../../auth/ui/profile_sheet.dart';
import '../../prayer_times/ui/next_prayer_banner.dart';
import '../logic/tasbih_controller.dart';

class _DhikrBubble {
  final int id;
  final String text;
  final double startX;
  final AnimationController controller;

  _DhikrBubble({
    required this.id,
    required this.text,
    required this.startX,
    required this.controller,
  });
}

class TasbihScreen extends ConsumerStatefulWidget {
  const TasbihScreen({super.key});

  @override
  ConsumerState<TasbihScreen> createState() => _TasbihScreenState();
}

class _TasbihScreenState extends ConsumerState<TasbihScreen>
    with TickerProviderStateMixin {
  final List<_DhikrBubble> _bubbles = [];
  final math.Random _rng = math.Random();
  int _nextBubbleId = 0;
  bool _circlePulse = false;

  void _spawnBubble(String text) {
    final ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    );
    final bubble = _DhikrBubble(
      id: _nextBubbleId++,
      text: text,
      startX: (_rng.nextDouble() * 200) - 100,
      controller: ctrl,
    );
    setState(() {
      _bubbles.add(bubble);
      _circlePulse = true;
    });
    Future.delayed(const Duration(milliseconds: 260), () {
      if (mounted) setState(() => _circlePulse = false);
    });
    ctrl.forward().whenComplete(() {
      if (mounted) {
        setState(() => _bubbles.removeWhere((b) => b.id == bubble.id));
      }
      ctrl.dispose();
    });
  }

  @override
  void dispose() {
    for (final b in _bubbles) {
      b.controller.dispose();
    }
    super.dispose();
  }

  void _showDeleteCustomDhikrDialog(
    BuildContext context,
    TasbihController controller,
    String id,
    String title,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('حذف الذكر المخصص'),
        content: Text('هل تريد حذف "$title" من قائمتك؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              controller.deleteCustomDhikr(id);
              Navigator.pop(ctx);
            },
            child: const Text('حذف'),
          ),
        ],
      ),
    );
  }

  void _showResetDialog(BuildContext context, TasbihController controller, String currentTitle) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('تصفير العدّاد'),
        content: const Text('اختر نوع التصفير المطلوب:'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء'),
          ),
          OutlinedButton(
            onPressed: () {
              controller.resetCurrent();
              Navigator.pop(ctx);
            },
            child: Text('تصفير "$currentTitle" فقط'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              controller.resetAll();
              Navigator.pop(ctx);
            },
            child: const Text('تصفير الكل'),
          ),
        ],
      ),
    );
  }

  void _showAddCustomDhikrDialog(
    BuildContext context,
    TasbihController controller,
  ) {
    final titleCtrl = TextEditingController();
    final targetCtrl = TextEditingController(text: '33');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('إضافة ذكر مخصص'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleCtrl,
              decoration: const InputDecoration(
                labelText: 'نص الذكر (مثال: يا حي يا قيوم)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: targetCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'الهدف (مثال: 33 أو 100)',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () {
              final t = int.tryParse(targetCtrl.text) ?? 33;
              controller.addCustomDhikr(titleCtrl.text, t);
              Navigator.pop(ctx);
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<TasbihState>(tasbihControllerProvider, (prev, next) {
      final prevTotal = prev?.todayTotal ?? next.todayTotal;
      final diff = next.todayTotal - prevTotal;
      if (diff > 0) {
        final countToSpawn = diff > 3 ? 3 : diff;
        for (var i = 0; i < countToSpawn; i++) {
          Future.delayed(Duration(milliseconds: i * 110), () {
            if (mounted) _spawnBubble(next.activeDhikr.title);
          });
        }
      }
    });

    final state = ref.watch(tasbihControllerProvider);
    final controller = ref.read(tasbihControllerProvider.notifier);
    final isSignedIn = SupabaseConfig.isConfigured &&
        Supabase.instance.client.auth.currentUser != null;
    final themePreset = ref.watch(themeControllerProvider);
    final lang = ref.watch(languageProvider);
    final isAnon = ref.watch(anonymousModeProvider);

    return SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Column(
            children: [
              // Majestic Arabic Calligraphic Quranic Verse Top Banner
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'وَتَزَوَّدُوا فَإِنَّ خَيْرَ الزَّادِ التَّقْوَىٰ',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.amiri(
                      fontSize: 32,
                      fontWeight: FontWeight.w700,
                      height: 1.45,
                      color: themePreset.accent,
                      shadows: [
                        Shadow(
                          color: themePreset.accent.withValues(alpha: 0.32),
                          blurRadius: 16,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              // Clean Action & Daily Total Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${S.tr(lang, 'today_total')} ${state.todayTotal}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: themePreset.primary,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  Row(
                    children: [
                      IconButton(
                  tooltip: 'المتصدرون',
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: themePreset.isLight
                                ? const [Color(0xFFF7F4EC), Color(0xFFEBE6D9)]
                                : [
                                    Color.lerp(const Color(0xFF0A1412), themePreset.primary, 0.22)!,
                                    const Color(0xFF070D0B),
                                  ],
                          ),
                        ),
                        child: Scaffold(
                          backgroundColor: Colors.transparent,
                          appBar: AppBar(
                            backgroundColor: Colors.transparent,
                            elevation: 0,
                            foregroundColor: themePreset.isLight ? const Color(0xFF1A1A1A) : Colors.white,
                            title: const Text('المتصدرون'),
                          ),
                          body: const SafeArea(
                            top: false,
                            child: ScoreboardScreen(),
                          ),
                        ),
                      ),
                    ),
                  ),
                  icon: Icon(
                    Icons.emoji_events_rounded,
                    color: themePreset.accent,
                  ),
                ),
                IconButton(
                  tooltip: 'الإعدادات',
                  onPressed: () {
                    bool vib = state.vibrationEnabled;
                    bool notif = state.notificationsEnabled;
                    showModalBottomSheet(
                      context: context,
                      useRootNavigator: true,
                      isScrollControlled: true,
                      barrierColor: Colors.black.withValues(alpha: 0.65),
                      backgroundColor: themePreset.isLight
                          ? const Color(0xFFF7F5EE)
                          : Color.lerp(const Color(0xFF0E1916), themePreset.primary, 0.16),
                      shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                      ),
                      builder: (sheetCtx) => StatefulBuilder(
                        builder: (ctx, setSheetState) => SafeArea(
                          child: Directionality(
                            textDirection: TextDirection.rtl,
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 40,
                                    height: 4,
                                    margin: const EdgeInsets.only(bottom: 14),
                                    decoration: BoxDecoration(
                                      color: Colors.grey.withValues(alpha: 0.4),
                                      borderRadius: BorderRadius.circular(2),
                                    ),
                                  ),
                                  const Text(
                                    'الإعدادات',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  SwitchListTile(
                                    secondary: Icon(Icons.vibration_rounded, color: themePreset.primary),
                                    title: const Text('الاهتزاز'),
                                    value: vib,
                                    activeTrackColor: themePreset.primary,
                                    onChanged: (_) {
                                      controller.toggleVibration();
                                      setSheetState(() => vib = !vib);
                                    },
                                  ),
                                  SwitchListTile(
                                    secondary: Icon(Icons.notifications_active_rounded, color: themePreset.accent),
                                    title: const Text('التنبيهات والصوت'),
                                    value: notif,
                                    activeTrackColor: themePreset.primary,
                                    onChanged: (_) {
                                      controller.toggleNotifications();
                                      setSheetState(() => notif = !notif);
                                    },
                                  ),
                                  ListTile(
                                    leading: Icon(Icons.palette_rounded, color: themePreset.primary),
                                    title: const Text('المظهر والألوان'),
                                    trailing: const Icon(Icons.chevron_left_rounded),
                                    onTap: () {
                                      Navigator.of(sheetCtx).pop();
                                      showThemePickerSheet(context, ref);
                                    },
                                  ),
                                  ListTile(
                                    leading: Icon(Icons.language_rounded, color: themePreset.accent),
                                    title: const Text('اللغة'),
                                    trailing: const Icon(Icons.chevron_left_rounded),
                                    onTap: () {
                                      Navigator.of(sheetCtx).pop();
                                      showLanguagePickerSheet(context, ref);
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                  icon: Icon(
                    Icons.settings_rounded,
                    color: themePreset.primary,
                  ),
                ),
                IconButton(
                        tooltip: 'تصفير العدّاد',
                        onPressed: () => _showResetDialog(context, controller, state.activeDhikr.title),
                        icon: const Icon(Icons.refresh_rounded),
                      ),
                      IconButton(
                        tooltip: 'حسابي',
                        onPressed: () => showModalBottomSheet(
                          context: context,
                          isScrollControlled: true,
                          builder: (_) => const ProfileSheet(),
                        ),
                        icon: Icon(
                          isAnon
                              ? Icons.visibility_off_rounded
                              : Icons.account_circle_rounded,
                          color: isAnon
                              ? themePreset.accent
                              : (isSignedIn ? themePreset.primary : Colors.grey),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Live Next Prayer Countdown Bar
              const NextPrayerBanner(),
              const SizedBox(height: 12),

              // Horizontal Dhikr Pills with checkmark underneath when >= 33
              SizedBox(
                height: 64,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: state.presets.length + 1,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    if (index == state.presets.length) {
                      return InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () =>
                            _showAddCustomDhikrDialog(context, controller),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.16),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.add_rounded, size: 18),
                              SizedBox(width: 4),
                              Text(S.tr(lang, 'custom_dhikr'), style: const TextStyle(fontSize: 13)),
                            ],
                          ),
                        ),
                      );
                    }

                    final preset = state.presets[index];
                    final selected = preset.id == state.activeDhikr.id;
                    final c = state.countsByDhikr[preset.id] ?? 0;
                    final isCustom = preset.id.startsWith('custom_');

                    return InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () => controller.selectDhikr(preset),
                      onLongPress: isCustom
                          ? () => _showDeleteCustomDhikrDialog(
                                context,
                                controller,
                                preset.id,
                                preset.title,
                              )
                          : null,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        padding: const EdgeInsets.symmetric(horizontal: 15),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: selected
                              ? themePreset.primary.withValues(alpha: 0.22)
                              : Theme.of(context).cardTheme.color,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: selected
                                ? themePreset.primary
                                : Colors.white.withValues(alpha: 0.08),
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  preset.title,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: selected
                                        ? (themePreset.isLight
                                            ? Colors.black
                                            : Colors.white)
                                        : (themePreset.isLight
                                            ? Colors.black87
                                            : Colors.grey[300]),
                                  ),
                                ),
                                if (isCustom) ...[
                                  const SizedBox(width: 6),
                                  GestureDetector(
                                    onTap: () => _showDeleteCustomDhikrDialog(
                                      context,
                                      controller,
                                      preset.id,
                                      preset.title,
                                    ),
                                    child: Icon(
                                      Icons.close_rounded,
                                      size: 16,
                                      color: Colors.redAccent
                                          .withValues(alpha: 0.85),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            if (c > 0) ...[
                              const SizedBox(height: 3),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (c >= 33) ...[
                                    Icon(
                                      Icons.check_circle_rounded,
                                      size: 15,
                                      color: themePreset.primary,
                                    ),
                                    const SizedBox(width: 4),
                                  ],
                                  Text(
                                    '$c',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: c >= 33
                                          ? themePreset.primary
                                          : themePreset.accent,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 10),

              // Bold Target 33 Badge
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: themePreset.accent.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: themePreset.accent.withValues(alpha: 0.65),
                    width: 1.3,
                  ),
                ),
                child: Text(
                  S.tr(lang, 'target_33'),
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: themePreset.accent,
                  ),
                ),
              ),

              // Main Center Stage with Flying Dhikr Bubbles!
              Expanded(
                child: Stack(
                  alignment: Alignment.center,
                  clipBehavior: Clip.none,
                  children: [
                    // Main Pulsing Tasbih Circle
                    GestureDetector(
                      onTap: () => controller.incrementBy(1),
                      child: AnimatedScale(
                        scale: _circlePulse ? 1.05 : 1.0,
                        duration: const Duration(milliseconds: 200),
                        curve: Curves.easeOutBack,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          width: 256,
                          height: 256,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              center: const Alignment(-0.35, -0.35),
                              radius: 0.95,
                              colors: [
                                themePreset.circleLight,
                                themePreset.circleDark,
                              ],
                            ),
                            border: Border.all(
                              color: state.isListening
                                  ? themePreset.primary.withValues(alpha: 0.7)
                                  : (themePreset.isLight
                                      ? Colors.white
                                      : Colors.white.withValues(alpha: 0.14)),
                              width: 2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(
                                  alpha: themePreset.isLight ? 0.16 : 0.55,
                                ),
                                blurRadius: 28,
                                offset: const Offset(10, 16),
                              ),
                              BoxShadow(
                                color: (themePreset.isLight
                                        ? Colors.white
                                        : themePreset.primary)
                                    .withValues(
                                  alpha: state.isListening ? 0.42 : 0.18,
                                ),
                                blurRadius: state.isListening ? 44 : 20,
                                offset: const Offset(-6, -8),
                              ),
                            ],
                          ),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              SizedBox(
                                width: 228,
                                height: 228,
                                child: CircularProgressIndicator(
                                  value: state.progress == 0 && state.count > 0
                                      ? 1.0
                                      : state.progress,
                                  strokeWidth: 10,
                                  strokeCap: StrokeCap.round,
                                  backgroundColor:
                                      Colors.white.withValues(alpha: 0.07),
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    state.justHitMilestone
                                        ? themePreset.accent
                                        : themePreset.primary,
                                  ),
                                ),
                              ),
                              Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    state.activeDhikr.title,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(
                                          color: themePreset.accent,
                                          fontWeight: FontWeight.w700,
                                        ),
                                  ),
                                  const SizedBox(height: 6),
                                  AnimatedSwitcher(
                                    duration: const Duration(milliseconds: 180),
                                    transitionBuilder: (child, anim) =>
                                        ScaleTransition(
                                      scale: anim,
                                      child: child,
                                    ),
                                    child: Text(
                                      '${state.count}',
                                      key: ValueKey(state.count),
                                      style: Theme.of(context)
                                          .textTheme
                                          .displayLarge
                                          ?.copyWith(
                                            fontWeight: FontWeight.w800,
                                            fontSize: 66,
                                          ),
                                    ),
                                  ),
                                  Text(
                                    'الدورة ${state.completedCycles + 1} • الهدف ${state.target}',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(color: Colors.grey),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    // Flying Dhikr Bubbles that launch and absorb into the center circle
                    ..._bubbles.map((bubble) {
                      return AnimatedBuilder(
                        animation: bubble.controller,
                        builder: (_, __) {
                          final t = Curves.easeInOutCubic
                              .transform(bubble.controller.value);
                          final dx = bubble.startX * (1 - t);
                          final dy = 185 * (1 - t);
                          final scale = 1.05 - (0.65 * t);
                          final opacity = t < 0.75 ? 1.0 : (1.0 - t) / 0.25;

                          return Transform.translate(
                            offset: Offset(dx, dy),
                            child: Transform.scale(
                              scale: scale,
                              child: Opacity(
                                opacity: opacity.clamp(0.0, 1.0),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 18,
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        themePreset.primary,
                                        themePreset.accent,
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(30),
                                    boxShadow: [
                                      BoxShadow(
                                        color: themePreset.primary
                                            .withValues(alpha: 0.45),
                                        blurRadius: 16,
                                      ),
                                    ],
                                  ),
                                  child: Text(
                                    bubble.text,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      );
                    }),
                  ],
                ),
              ),

              // Minimal error-only subtle status (NO "سمعتك بتقول" clutter!)
              if (state.statusMessage != null && !state.isListening) ...[
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Text(
                    state.statusMessage!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 12, color: Colors.amber),
                  ),
                ),
              ],

              // Sleek Hands-Free Mic Button
              SizedBox(
                width: double.infinity,
                height: 58,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
            backgroundColor: state.isListening ? Colors.redAccent : (themePreset.primary.computeLuminance() > 0.65 ? const Color(0xFF282D35) : themePreset.primary),
            foregroundColor: Colors.white,
            elevation: (!state.isListening && themePreset.primary.computeLuminance() > 0.65) ? 4 : 0,
            shadowColor: Colors.black54,
            side: (!state.isListening && themePreset.primary.computeLuminance() > 0.65) ? const BorderSide(color: Color(0x66E2E8F0), width: 1.2) : BorderSide.none,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          ),
                  onPressed: controller.toggleVoiceListening,
                  icon: Icon(
                    state.isListening ? Icons.stop_rounded : Icons.mic_rounded,
                    size: 26,
                  ),
                  label: Text(
                    state.isListening
                        ? S.tr(lang, 'stop_voice')
                        : S.tr(lang, 'start_voice'),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 6),
            ],
          ),
        ),
      );
  }
}
