import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/l10n/app_strings.dart';
import '../core/theme/app_theme.dart';
import '../features/adhkar/ui/adhkar_screen.dart';
import '../features/prayer_times/ui/prayer_screen.dart';
import '../features/qibla/ui/qibla_screen.dart';
import '../features/quran/ui/quran_screen.dart';
import '../features/scoreboard/ui/scoreboard_screen.dart';
import '../features/tasbih/data/dhikr_presets.dart';
import '../features/tasbih/logic/tasbih_controller.dart';
import '../features/tasbih/ui/tasbih_screen.dart';

class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key});

  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell> {
  int _index = 0;

  static const _screens = [
    TasbihScreen(),
    QuranScreen(),
    AdhkarScreen(),
    PrayerScreen(),
    QiblaScreen(),
    ScoreboardScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final preset = ref.watch(themeControllerProvider);
    final lang = ref.watch(languageProvider);
    final counts =
        ref.watch(tasbihControllerProvider.select((s) => s.countsByDhikr));
    final litLanterns =
        kDefaultDhikrPresets.map((p) => (counts[p.id] ?? 0) >= 33).toList();

    final items = [
      (Icons.mic_none_rounded, Icons.mic_rounded, S.tr(lang, 'tab_tasbih')),
      (Icons.auto_stories_outlined, Icons.auto_stories_rounded, S.tr(lang, 'tab_quran')),
      (Icons.menu_book_outlined, Icons.menu_book_rounded, S.tr(lang, 'tab_adhkar')),
      (Icons.access_time_rounded, Icons.access_time_filled_rounded, S.tr(lang, 'tab_prayer')),
      (Icons.explore_outlined, Icons.explore_rounded, S.tr(lang, 'tab_qibla')),
      (Icons.emoji_events_outlined, Icons.emoji_events_rounded, S.tr(lang, 'tab_board')),
    ];

    return ThreeDBackground(
      preset: preset,
      litLanterns: litLanterns,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        extendBody: true,
        body: Padding(
          padding: const EdgeInsets.only(top: 52, bottom: 86),
          child: IndexedStack(index: _index, children: _screens),
        ),
        bottomNavigationBar: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(36),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
                child: Container(
                  height: 64,
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                  decoration: BoxDecoration(
                    color: (preset.isLight
                            ? Colors.white
                            : const Color(0xFF0A0D10))
                        .withValues(alpha: preset.isLight ? 0.82 : 0.78),
                    borderRadius: BorderRadius.circular(36),
                    border: Border.all(
                      color: (preset.isLight ? Colors.black : Colors.white)
                          .withValues(alpha: 0.14),
                      width: 1.1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(
                          alpha: preset.isLight ? 0.14 : 0.45,
                        ),
                        blurRadius: 24,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(items.length, (i) {
                      final selected = _index == i;
                      final (iconOut, iconSel, label) = items[i];
                      return Expanded(
                        flex: selected ? 2 : 1,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => setState(() => _index = i),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 260),
                            curve: Curves.easeOutCubic,
                            height: double.infinity,
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            decoration: BoxDecoration(
                              color: selected
                                  ? preset.primary.withValues(
                                      alpha: preset.isLight ? 0.18 : 0.28,
                                    )
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(28),
                              border: selected
                                  ? Border.all(
                                      color: preset.primary
                                          .withValues(alpha: 0.45),
                                      width: 1,
                                    )
                                  : null,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                AnimatedScale(
                                  scale: selected ? 1.16 : 0.96,
                                  duration: const Duration(milliseconds: 240),
                                  child: Icon(
                                    selected ? iconSel : iconOut,
                                    size: 22,
                                    color: selected
                                        ? (preset.isLight
                                            ? preset.primary
                                            : Colors.white)
                                        : (preset.isLight
                                            ? Colors.black54
                                            : Colors.white60),
                                  ),
                                ),
                                if (selected) ...[
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      label,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: preset.isLight
                                            ? preset.primary
                                            : Colors.white,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
