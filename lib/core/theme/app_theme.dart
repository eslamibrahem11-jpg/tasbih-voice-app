import 'package:flutter/foundation.dart';
import 'dart:math' as math;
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
    nameAr: 'زمردي',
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
    nameAr: 'عنّابي',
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
    nameAr: 'أسود',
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
    nameAr: 'أبيض',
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
    nameAr: 'أحمر',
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
    nameAr: 'أزرق',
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
          GoogleFonts.cairo(fontSize: 10.5, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}

class ThreeDBackground extends StatelessWidget {
  final AppThemePreset preset;
  final List<bool> litLanterns;
  final Widget child;

  const ThreeDBackground({
    super.key,
    required this.preset,
    this.litLanterns = const [],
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
          // Top-right Ambient Light Orb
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
          // Bottom-left Depth Orb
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
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: _IslamicArtBackgroundPainter(
                  color: preset.primary,
                  accent: preset.accent,
                  isLight: preset.isLight,
                  litLanterns: litLanterns,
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
                'اختر مظهر التطبيق',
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
                          // Sphere preview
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


class _IslamicArtBackgroundPainter extends CustomPainter {
  final Color color;
  final Color accent;
  final bool isLight;
  final List<bool> litLanterns;

  _IslamicArtBackgroundPainter({
    required this.color,
    required this.accent,
    required this.isLight,
    required this.litLanterns,
  });

  void _drawSkyStar(Canvas canvas, Offset center, double r, Paint paint) {
    final path = Path();
    for (var i = 0; i < 8; i++) {
      final radius = i.isEven ? r : r * 0.28;
      final angle = i * math.pi / 4;
      final p = Offset(
        center.dx + math.cos(angle) * radius,
        center.dy + math.sin(angle) * radius,
      );
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  void _drawHangingCrescent(Canvas canvas, double x, double stringEndY, Color gold) {
    final linePaint = Paint()
      ..color = gold.withValues(alpha: isLight ? 0.22 : 0.18)
      ..strokeWidth = 0.9;
    stringEndY = stringEndY + 46.0;
    canvas.drawLine(Offset(x, 0), Offset(x, stringEndY - 6), linePaint);

    final ringPaint = Paint()
      ..color = gold.withValues(alpha: isLight ? 0.32 : 0.25)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    canvas.drawCircle(Offset(x, stringEndY - 3), 3, ringPaint);

    // Delicate hollow golden crescent
    final outer = Path()
      ..addOval(Rect.fromCircle(center: Offset(x, stringEndY + 11), radius: 10));
    final inner = Path()
      ..addOval(Rect.fromCircle(center: Offset(x + 4.5, stringEndY + 8.5), radius: 8.5));
    final crescent = Path.combine(PathOperation.difference, outer, inner);
    canvas.drawPath(crescent, ringPaint);
  }

  void _drawLantern(
    Canvas canvas,
    double x,
    double topY,
    bool isLit,
    Color gold,
  ) {
    // 1. Slender hanging string from top edge
    final stringPaint = Paint()
      ..color = gold.withValues(alpha: isLit ? 0.55 : (isLight ? 0.24 : 0.18))
      ..strokeWidth = 0.9;
    canvas.drawLine(Offset(x, 0), Offset(x, topY - 4), stringPaint);

    // Small top ring
    final strokePaint = Paint()
      ..color = gold.withValues(alpha: isLit ? 0.85 : (isLight ? 0.34 : 0.24))
      ..style = PaintingStyle.stroke
      ..strokeWidth = isLit ? 1.35 : 1.0;
    canvas.drawCircle(Offset(x, topY - 2), 3.0, strokePaint);

    const w = 16.0;
    const h = 23.0;
    final bodyTop = topY + 6.0;
    final bodyBot = bodyTop + h;
    final center = Offset(x, bodyTop + h * 0.48);

    // 2. If Lit (dhikr reached 33+), paint warm radiant golden glow behind & inside lantern!
    if (isLit) {
      final haloRect = Rect.fromCircle(center: center, radius: 52);
      final haloPaint = Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFFFF3B0).withValues(alpha: isLight ? 0.55 : 0.42),
            gold.withValues(alpha: isLight ? 0.28 : 0.22),
            Colors.transparent,
          ],
          stops: const [0.0, 0.45, 1.0],
        ).createShader(haloRect);
      canvas.drawCircle(center, 52, haloPaint);

      final innerGlow = Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFFFFBE6).withValues(alpha: 0.92),
            const Color(0xFFF5C542).withValues(alpha: 0.72),
          ],
        ).createShader(Rect.fromCenter(center: center, width: w, height: h));
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(x - w / 2 + 2, bodyTop + 2, x + w / 2 - 2, bodyBot - 2),
          const Radius.circular(3),
        ),
        innerGlow,
      );
    }

    // 3. Top dome cap of lantern
    final dome = Path()
      ..moveTo(x - w * 0.42, bodyTop)
      ..quadraticBezierTo(x, topY - 1, x + w * 0.42, bodyTop);
    canvas.drawPath(dome, strokePaint);

    // Top cornice & bottom cornice bars
    canvas.drawRect(
      Rect.fromLTRB(x - w * 0.54, bodyTop, x + w * 0.54, bodyTop + 3),
      strokePaint,
    );
    canvas.drawRect(
      Rect.fromLTRB(x - w * 0.54, bodyBot - 3, x + w * 0.54, bodyBot),
      strokePaint,
    );

    // Main lantern frame
    canvas.drawRect(
      Rect.fromLTRB(x - w * 0.46, bodyTop + 3, x + w * 0.46, bodyBot - 3),
      strokePaint,
    );

    // Inner Islamic pointed arch window
    final arch = Path()
      ..moveTo(x - w * 0.28, bodyBot - 4)
      ..lineTo(x - w * 0.28, bodyTop + 10)
      ..quadraticBezierTo(x, bodyTop + 4, x + w * 0.28, bodyTop + 10)
      ..lineTo(x + w * 0.28, bodyBot - 4);
    canvas.drawPath(arch, strokePaint);

    // Bottom curved base
    final baseCurve = Path()
      ..moveTo(x - w * 0.36, bodyBot)
      ..quadraticBezierTo(x, bodyBot + 5, x + w * 0.36, bodyBot);
    canvas.drawPath(baseCurve, strokePaint);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final gold = accent;

    // 1. Subtle decorative scalloped garlands along the very top edge
    final garlandPaint = Paint()
      ..color = gold.withValues(alpha: isLight ? 0.22 : 0.16)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9;
    final segW = size.width / 4;
    for (var i = 0; i < 4; i++) {
      final sx = i * segW;
      final gPath = Path()
        ..moveTo(sx, 0)
        ..quadraticBezierTo(sx + segW / 2, 13, sx + segW, 0);
      canvas.drawPath(gPath, garlandPaint);
    }

    // 2. Subtle sky stars scattered across upper sky (NO hanging stars!)
    final starPaint = Paint()
      ..color = gold.withValues(alpha: isLight ? 0.35 : 0.28)
      ..style = PaintingStyle.fill;
    const starCoords = [
      (0.06, 0.08, 3.2),
      (0.18, 0.05, 2.2),
      (0.33, 0.09, 2.8),
      (0.50, 0.04, 3.0),
      (0.66, 0.08, 2.4),
      (0.82, 0.05, 3.2),
      (0.94, 0.10, 2.5),
      (0.14, 0.19, 2.0),
      (0.47, 0.16, 2.2),
      (0.77, 0.18, 2.4),
      (0.91, 0.22, 2.0),
    ];
    for (final (fx, fy, r) in starCoords) {
      _drawSkyStar(canvas, Offset(size.width * fx, size.height * fy), r, starPaint);
    }

    // 3. Two delicate hanging crescents tucked cleanly between lanterns
    _drawHangingCrescent(canvas, size.width * 0.33, 22, gold);
    _drawHangingCrescent(canvas, size.width * 0.67, 20, gold);

    // 4. Six Hanging Lanterns — each tied 1-to-1 to the 6 core Adhkar (lights up when >= 33!)
    const lanternLayout = [
      (0.08, 22.0),
      (0.22, 14.0),
      (0.42, 24.0),
      (0.58, 24.0),
      (0.78, 14.0),
      (0.92, 22.0),
    ];
    for (var i = 0; i < lanternLayout.length; i++) {
      final (fx, _baseTopY) = lanternLayout[i];
      final topY = _baseTopY + 46.0;
      final isLit = i < litLanterns.length ? litLanterns[i] : false;
      _drawLantern(canvas, size.width * fx, topY, isLit, gold);
    }

    // 5. Subtle Mosque Dome Silhouette at bottom edge
    final silhouettePaint = Paint()
      ..color = color.withValues(alpha: isLight ? 0.05 : 0.06)
      ..style = PaintingStyle.fill;
    final baseY = size.height;
    final cx = size.width * 0.5;
    final domeW = size.width * 0.42;
    const domeH = 80.0;
    final dome = Path()
      ..moveTo(cx - domeW / 2, baseY)
      ..quadraticBezierTo(cx - domeW * 0.42, baseY - domeH * 0.72, cx, baseY - domeH)
      ..quadraticBezierTo(cx + domeW * 0.42, baseY - domeH * 0.72, cx + domeW / 2, baseY)
      ..close();
    canvas.drawPath(dome, silhouettePaint);
  }

  @override
  bool shouldRepaint(covariant _IslamicArtBackgroundPainter old) =>
      old.color != color ||
      old.accent != accent ||
      old.isLight != isLight ||
      !listEquals(old.litLanterns, litLanterns);
}
