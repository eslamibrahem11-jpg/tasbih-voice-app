import '../features/quran/ui/quran_screen.dart';
import '../features/tasbih/data/dhikr_presets.dart';
import '../features/tasbih/logic/tasbih_controller.dart';
import '../core/l10n/app_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme/app_theme.dart';
import '../features/adhkar/ui/adhkar_screen.dart';
import '../features/prayer_times/ui/prayer_screen.dart';
import '../features/qibla/ui/qibla_screen.dart';
import '../features/scoreboard/ui/scoreboard_screen.dart';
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
    final counts = ref.watch(tasbihControllerProvider.select((s) => s.countsByDhikr));
    final litLanterns = kDefaultDhikrPresets
        .map((p) => (counts[p.id] ?? 0) >= 33)
        .toList();
    return ThreeDBackground(
      preset: preset,
      litLanterns: litLanterns,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Padding(
          padding: const EdgeInsets.only(top: 52),
          child: IndexedStack(index: _index, children: _screens),
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (i) => setState(() => _index = i),
          destinations: [
            NavigationDestination(
              icon: Icon(Icons.mic_none_rounded),
              selectedIcon: Icon(Icons.mic_rounded),
              label: S.tr(lang, 'tab_tasbih'),
            ),
            NavigationDestination(
              icon: Icon(Icons.auto_stories_outlined),
              selectedIcon: Icon(Icons.auto_stories_rounded),
              label: S.tr(lang, 'tab_quran'),
            ),
            NavigationDestination(
              icon: Icon(Icons.menu_book_outlined),
              selectedIcon: Icon(Icons.menu_book_rounded),
              label: S.tr(lang, 'tab_adhkar'),
            ),
            NavigationDestination(
              icon: Icon(Icons.access_time_rounded),
              selectedIcon: Icon(Icons.access_time_filled_rounded),
              label: S.tr(lang, 'tab_prayer'),
            ),
            NavigationDestination(
              icon: Icon(Icons.explore_outlined),
              selectedIcon: Icon(Icons.explore_rounded),
              label: S.tr(lang, 'tab_qibla'),
            ),
            NavigationDestination(
              icon: Icon(Icons.emoji_events_outlined),
              selectedIcon: Icon(Icons.emoji_events_rounded),
              label: S.tr(lang, 'tab_board'),
            ),
          ],
        ),
      ),
    );
  }
}
