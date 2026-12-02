import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppThemePreset {
  final String id;
  final String nameAr;
  final bool isLight;
  final Color primary;
  final Color accent;
  final Color bgTop;
  final Color bgMid;
  final Color bgBottom;
  final Color orbPrimary;
  final Color orbSecondary;
  final Color cardColor;
  final Color circleLight;
  final Color circleDark;

  const AppThemePreset({
    required this.id,
    required this.nameAr,
    required this.isLight,
    required this.primary,
    required this.accent,
    required this.bgTop,
    required this.bgMid,
    required this.bgBottom,
    required this.orbPrimary,
    required this.orbSecondary,
    required this.cardColor,
    required this.circleLight,
    required this.circleDark,
  });
}

const List<AppThemePreset> kAppThemes = [
  AppThemePreset(
    id: 'emerald',
    nameAr: 'زمردي 3D',
    isLight: false,
    primary: Color(0xFF10B981),
    accent: Color(0xFFD4AF37),
    bgTop: Color(0xFF071A15),
    bgMid: Color(0xFF0B1418),
    bgBottom: Color(0xFF050A0C),
    orbPrimary: Color(0xFF10B981),
    orbSecondary: Color(0xFFD4AF37),
    cardColor: Color(0xFF132227),
    circleLight: Color(0xFF1E3A34),
    circleDark: Color(0xFF0A161A),
  ),
  AppThemePreset(
    id: 'burgundy',
    nameAr: 'برغندي 3D',
    isLight: false,
    primary: Color(0xFFE11D48),
    accent: Color(0xFFE8C574),
    bgTop: Color(0xFF3A0A1B),
    bgMid: Color(0xFF1F0610),
    bgBottom: Color(0xFF0F0308),
    orbPrimary: Color(0xFFBE123C),
    orbSecondary: Color(0xFFE8C574),
    cardColor: Color(0xFF2B0B17),
    circleLight: Color(0xFF5C152E),
    circleDark: Color(0xFF1B050D),
  ),
  AppThemePreset(
    id: 'obsidian',
    nameAr: 'أسود 3D',
    isLight: false,
    primary: Color(0xFFE2E8F0),
    accent: Color(0xFF94A3B8),
    bgTop: Color(0xFF181A20),
    bgMid: Color(0xFF0C0D10),
    bgBottom: Color(0xFF040406),
    orbPrimary: Color(0xFF475569),
    orbSecondary: Color(0xFFCBD5E1),
    cardColor: Color(0xFF14161B),
    circleLight: Color(0xFF2A2E38),
    circleDark: Color(0xFF090A0D),
  ),
  AppThemePreset(
    id: 'pearl',
    nameAr: 'أبيض 3D',
    isLight: true,
    primary: Color(0xFF0F766E),
    accent: Color(0xFFB45309),
    bgTop: Color(0xFFFFFFFF),
    bgMid: Color(0xFFF1F5F9),
    bgBottom: Color(0xFFE2E8F0),
    orbPrimary: Color(0xFF5EEAD4),
    orbSecondary: Color(0xFFFDE68A),
    cardColor: Color(0xFFFFFFFF),
    circleLight: Color(0xFFFFFFFF),
    circleDark: Color(0xFFDCE4EE),
  ),
  AppThemePreset(
    id: 'ruby',
    nameAr: 'أحمر 3D',
    isLight: false,
    primary: Color(0xFFEF4444),
    accent: Color(0xFFFBBF24),
    bgTop: Color(0xFF450A0A),
    bgMid: Color(0xFF240608),
    bgBottom: Color(0xFF110203),
    orbPrimary: Color(0xFFDC2626),
    orbSecondary: Color(0xFFF59E0B),
    cardColor: Color(0xFF310B0E),
    circleLight: Color(0xFF6B1419),
    circleDark: Color(0xFF1E0507),
  ),
  AppThemePreset(
    id: 'sapphire',
    nameAr: 'أزرق 3D',
    isLight: false,
    primary: Color(0xFF3B82F6),
    accent: Color(0xFF38BDF8),
    bgTop: Color(0xFF0B1F4B),
    bgMid: Color(0xFF07122B),
    bgBottom: Color(0xFF030816),
    orbPrimary: Color(0xFF2563EB),
    orbSecondary: Color(0xFF0EA5E9),
    cardColor: Color(0xFF102042),
    circleLight: Color(0xFF1D3B78),
    circleDark: Color(0xFF081229),
  ),
];

class ThemeController extends StateNotifier<AppThemePreset> {
  ThemeController() : super(kAppThemes.first) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('app_theme_id');
    if (saved != null) {
      final found = kAppThemes.where((t) => t.id == saved);
      if (found.isNotEmpty) state = found.first;
    }
  }

  Future<void> selectTheme(AppThemePreset preset) async {
    state = preset;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('app_theme_id', preset.id);
  }
}

final themeControllerProvider =
    StateNotifierProvider<ThemeController, AppThemePreset>(
  (ref) => ThemeController(),
);

class AppTheme {
  static const Color emeraldPrimary = Color(0xFF10B981);
  static const Color emeraldDeep = Color(0xFF065F46);
  static const Color goldAccent = Color(0xFFD4AF37);
  static const Color darkSurface = Color(0xFF0B1215);

  static ThemeData buildTheme(AppThemePreset preset) {
    final base = preset.isLight
        ? ThemeData.light(useMaterial3: true)
        : ThemeData.dark(useMaterial3: true);

    final bodyColor =
        preset.isLight ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9);
    final displayColor = preset.isLight ? const Color(0xFF020617) : Colors.white;

    return base.copyWith(
      scaffoldBackgroundColor: Colors.transparent,
      colorScheme: preset.isLight
          ? ColorScheme.light(
              primary: preset.primary,
              secondary: preset.accent,
              surface: preset.cardColor,
            )
          : ColorScheme.dark(
              primary: preset.primary,
              secondary: preset.accent,
              surface: preset.cardColor,
            ),
      textTheme: GoogleFonts.cairoTextTheme(base.textTheme).apply(
        bodyColor: bodyColor,
        displayColor: displayColor,
      ),
      cardTheme: CardThemeData(
        color: preset.cardColor.withValues(alpha: preset.isLight ? 0.88 : 0.78),
        elevation: preset.isLight ? 3 : 0,
        shadowColor: Colors.black.withValues(alpha: 0.14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(
            color: (preset.isLight ? Colors.black : Colors.white)
                .withValues(alpha: 0.08),
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor:
            preset.cardColor.withValues(alpha: preset.isLight ? 0.92 : 0.88),
        indicatorColor: preset.primary.withValues(alpha: 0.2),
        labelTextStyle: WidgetStateProperty.all(
          GoogleFonts.cairo(fontSize: 12, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

class ThreeDBackground extends StatelessWidget {
  final AppThemePreset preset;
  final Widget child;

  const ThreeDBackground({
    super.key,
    required this.preset,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 450),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [preset.bgTop, preset.bgMid, preset.bgBottom],
        ),
      ),
      child: Stack(
        children: [
          // Top-right 3D Ambient Light Orb
          Positioned(
            top: -110,
            right: -90,
            child: IgnorePointer(
              child: Container(
                width: 300,
                height: 300,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      preset.orbPrimary
                          .withValues(alpha: preset.isLight ? 0.24 : 0.26),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),
          // Bottom-left 3D Depth Orb
          Positioned(
            bottom: -120,
            left: -90,
            child: IgnorePointer(
              child: Container(
                width: 320,
                height: 320,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      preset.orbSecondary
                          .withValues(alpha: preset.isLight ? 0.26 : 0.18),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

void showThemePickerSheet(BuildContext context, WidgetRef ref) {
  showModalBottomSheet(
    context: context,
    showDragHandle: true,
    builder: (ctx) => Consumer(
      builder: (ctx, ref, _) {
        final active = ref.watch(themeControllerProvider);
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'اختر مظهر التطبيق (3D Themes)',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 16),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: kAppThemes.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.05,
                ),
                itemBuilder: (_, index) {
                  final t = kAppThemes[index];
                  final selected = t.id == active.id;
                  return InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () {
                      ref.read(themeControllerProvider.notifier).selectTheme(t);
                      Navigator.pop(ctx);
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [t.bgTop, t.bgBottom],
                        ),
                        border: Border.all(
                          color: selected
                              ? t.primary
                              : Colors.grey.withValues(alpha: 0.3),
                          width: selected ? 2.5 : 1,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: t.orbPrimary.withValues(alpha: 0.28),
                            blurRadius: selected ? 16 : 6,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // 3D Sphere preview
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: RadialGradient(
                                center: const Alignment(-0.35, -0.35),
                                colors: [
                                  Colors.white.withValues(alpha: 0.75),
                                  t.primary,
                                  t.circleDark,
                                ],
                                stops: const [0.0, 0.45, 1.0],
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.35),
                                  blurRadius: 8,
                                  offset: const Offset(2, 4),
                                ),
                              ],
                            ),
                            child: selected
                                ? Icon(
                                    Icons.check_rounded,
                                    color: t.isLight
                                        ? Colors.white
                                        : Colors.black87,
                                    size: 20,
                                  )
                                : null,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            t.nameAr,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: t.isLight ? Colors.black87 : Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    ),
  );
}
