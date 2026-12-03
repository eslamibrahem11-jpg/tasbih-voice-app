import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/l10n/app_strings.dart';
import '../core/theme/app_theme.dart';
import '../features/adhkar/ui/adhkar_screen.dart';
import '../features/prayer_times/ui/prayer_screen.dart';
import '../features/qibla/ui/qibla_screen.dart';
import '../features/quran/ui/quran_screen.dart';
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
    AdhkarScreen(),
    QuranScreen(),
    PrayerScreen(),
    QiblaScreen(),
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
      (Icons.menu_book_outlined, Icons.menu_book_rounded, S.tr(lang, 'tab_adhkar')),
      (Icons.auto_stories_outlined, Icons.auto_stories_rounded, S.tr(lang, 'tab_quran')),
      (Icons.access_time_rounded, Icons.access_time_filled_rounded, S.tr(lang, 'tab_prayer')),
      (Icons.explore_outlined, Icons.explore_rounded, S.tr(lang, 'tab_qibla')),
    ];

    return ThreeDBackground(
      preset: preset,
      litLanterns: litLanterns,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        extendBody: true,
        body: Padding(
          padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 24),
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
                  child: Builder(
                  builder: (context) {
                    Widget buildSideTab(int i) {
                      final selected = _index == i;
                      final (iconOut, iconSel, label) = items[i];
                      return Expanded(
                        flex: selected ? 3 : 2,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => setState(() => _index = i),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 240),
                            curve: Curves.easeOutCubic,
                            height: double.infinity,
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            decoration: BoxDecoration(
                              color: selected
                                  ? preset.primary.withValues(
                                      alpha: preset.isLight ? 0.18 : 0.28,
                                    )
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(28),
                              border: selected
                                  ? Border.all(
                                      color: preset.primary.withValues(alpha: 0.45),
                                      width: 1,
                                    )
                                  : null,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  selected ? iconSel : iconOut,
                                  size: 20,
                                  color: selected
                                      ? (preset.isLight ? preset.primary : Colors.white)
                                      : (preset.isLight
                                          ? Colors.black54
                                          : Colors.white60),
                                ),
                                if (selected) ...[
                                  const SizedBox(width: 4),
                                  Flexible(
                                    child: Text(
                                      label,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 11,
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
                    }

                    final qSelected = _index == 2;
                    final qFg = qSelected
                        ? const Color(0xFF231504)
                        : (preset.isLight
                            ? const Color(0xFF7A5410)
                            : const Color(0xFFF3D486));

                    return Row(
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              buildSideTab(0),
                              buildSideTab(1),
                            ],
                          ),
                        ),
                        SizedBox(
                          width: 96,
                          height: double.infinity,
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => setState(() => _index = 2),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 240),
                              curve: Curves.easeOutCubic,
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: qSelected
                                      ? const [Color(0xFFF1CF7A), Color(0xFFC8922F)]
                                      : [
                                          const Color(0xFFE5BE67).withValues(
                                            alpha: preset.isLight ? 0.28 : 0.22,
                                          ),
                                          const Color(0xFFB88326).withValues(
                                            alpha: preset.isLight ? 0.22 : 0.16,
                                          ),
                                        ],
                                ),
                                borderRadius: BorderRadius.circular(30),
                                border: Border.all(
                                  color: const Color(0xFFE8C26A).withValues(
                                    alpha: qSelected ? 0.95 : 0.65,
                                  ),
                                  width: qSelected ? 1.5 : 1.1,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFFD9A641).withValues(
                                      alpha: qSelected ? 0.42 : 0.18,
                                    ),
                                    blurRadius: qSelected ? 12 : 6,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      'الْقُرْآنُ الْكَرِيمُ',
                                      maxLines: 1,
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w800,
                                        height: 1.1,
                                        color: qFg,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Icon(
                                    Icons.menu_book_rounded,
                                    size: 18,
                                    color: qFg,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: Row(
                            children: [
                              buildSideTab(3),
                              buildSideTab(4),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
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
