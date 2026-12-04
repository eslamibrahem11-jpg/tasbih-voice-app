import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:qcf_quran/qcf_quran.dart' as qcf;
import 'package:quran/quran.dart' as quran;
import 'package:shared_preferences/shared_preferences.dart';

const List<int> _kJuzStartPages = [
  1, 22, 42, 62, 82, 102, 121, 142, 162, 182,
  201, 222, 242, 262, 282, 302, 322, 342, 362, 382,
  402, 422, 442, 462, 482, 502, 522, 542, 562, 582,
];

String _toArabicDigits(int number) {
  const digits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
  return number.toString().split('').map((c) {
    final i = int.tryParse(c);
    return i == null ? c : digits[i];
  }).join();
}

int _juzForPage(int page) {
  for (int i = _kJuzStartPages.length - 1; i >= 0; i--) {
    if (page >= _kJuzStartPages[i]) return i + 1;
  }
  return 1;
}

String _juzLabel(int juz) => 'الجزء ${_toArabicDigits(juz)}';

String _hizbLabelForPage(int page) {
  final juz = _juzForPage(page);
  final start = _kJuzStartPages[juz - 1];
  final end = juz < 30 ? _kJuzStartPages[juz] - 1 : quran.totalPagesCount;
  final totalInJuz = math.max(1, end - start + 1);
  final offset = (page - start).clamp(0, totalInJuz - 1);
  final eighth = ((offset * 8) / totalInJuz).floor().clamp(0, 7);
  final isSecondHizb = eighth >= 4;
  final hizbNum = (juz - 1) * 2 + (isSecondHizb ? 2 : 1);
  final quarter = eighth % 4;
  final h = _toArabicDigits(hizbNum);
  switch (quarter) {
    case 1:
      return 'ربع الحزب $h';
    case 2:
      return 'نصف الحزب $h';
    case 3:
      return 'ثلاثة أرباع الحزب $h';
    default:
      return 'الحزب $h';
  }
}

class QuranScreen extends ConsumerStatefulWidget {
  const QuranScreen({super.key});

  @override
  ConsumerState<QuranScreen> createState() => _QuranScreenState();
}

class _QuranScreenState extends ConsumerState<QuranScreen> {
  String _query = '';
  int? _bookmarkedPage;
  int _tabIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadBookmark();
  }

  Future<void> _loadBookmark() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() => _bookmarkedPage = prefs.getInt('quran_bookmark_page'));
    }
  }

  Future<void> _openPage(int pageNumber) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => _MushafReaderScreen(initialPage: pageNumber),
      ),
    );
    _loadBookmark();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primary = theme.colorScheme.primary;
    final cardColor = isDark
        ? Colors.white.withValues(alpha: 0.07)
        : Colors.black.withValues(alpha: 0.04);
    final textColor = isDark ? Colors.white : const Color(0xFF1A1A1A);
    final subColor = textColor.withValues(alpha: 0.65);

    final surahs = List.generate(quran.totalSurahCount, (i) => i + 1).where((s) {
      if (_query.trim().isEmpty) return true;
      final q = _query.trim();
      final ar = quran.getSurahNameArabic(s);
      final en = quran.getSurahName(s).toLowerCase();
      return ar.contains(q) || en.contains(q.toLowerCase()) || s.toString() == q;
    }).toList();

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Row(
                  children: [
                    Text(
                      'القرآن الكريم',
                      style: GoogleFonts.amiri(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                    const Spacer(),
                    if (_bookmarkedPage != null)
                      TextButton.icon(
                        onPressed: () => _openPage(_bookmarkedPage!),
                        icon: const Icon(Icons.bookmark, color: Color(0xFFD9383A), size: 18),
                        label: Text(
                          'ص ${_toArabicDigits(_bookmarkedPage!)}',
                          style: GoogleFonts.cairo(
                            fontWeight: FontWeight.bold,
                            color: textColor,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _tabIndex = 0),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            decoration: BoxDecoration(
                              color: _tabIndex == 0 ? primary : Colors.transparent,
                              borderRadius: BorderRadius.circular(11),
                            ),
                            child: Text(
                              'السور (١١٤)',
                              textAlign: TextAlign.center,
                              style: GoogleFonts.cairo(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: _tabIndex == 0 ? Colors.white : subColor,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _tabIndex = 1),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            decoration: BoxDecoration(
                              color: _tabIndex == 1 ? primary : Colors.transparent,
                              borderRadius: BorderRadius.circular(11),
                            ),
                            child: Text(
                              'الأجزاء والأحزاب',
                              textAlign: TextAlign.center,
                              style: GoogleFonts.cairo(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: _tabIndex == 1 ? Colors.white : subColor,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (_tabIndex == 0)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                  child: TextField(
                    onChanged: (v) => setState(() => _query = v),
                    style: GoogleFonts.cairo(color: textColor, fontSize: 14),
                    decoration: InputDecoration(
                      hintText: 'ابحث عن سورة...',
                      hintStyle: GoogleFonts.cairo(color: subColor, fontSize: 14),
                      prefixIcon: Icon(Icons.search, color: subColor),
                      filled: true,
                      fillColor: cardColor,
                      contentPadding: const EdgeInsets.symmetric(vertical: 10),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
              Expanded(
                child: _tabIndex == 0
                    ? ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 110),
                        itemCount: surahs.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final surahNum = surahs[index];
                          final startPage = quran.getPageNumber(surahNum, 1);
                          final isMakki = quran.getPlaceOfRevelation(surahNum) == 'Makkah';
                          final verses = quran.getVerseCount(surahNum);

                          return InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: () => _openPage(startPage),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                              decoration: BoxDecoration(
                                color: cardColor,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: textColor.withValues(alpha: 0.08),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 38,
                                    height: 38,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: primary.withValues(alpha: 0.16),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      _toArabicDigits(surahNum),
                                      style: GoogleFonts.amiri(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: primary,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'سورة ${quran.getSurahNameArabic(surahNum)}',
                                          style: GoogleFonts.amiri(
                                            fontSize: 20,
                                            fontWeight: FontWeight.bold,
                                            color: textColor,
                                          ),
                                        ),
                                        Text(
                                          '${isMakki ? 'مكية' : 'مدنية'} • ${_toArabicDigits(verses)} آية',
                                          style: GoogleFonts.cairo(
                                            fontSize: 12,
                                            color: subColor,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: textColor.withValues(alpha: 0.06),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      'ص ${_toArabicDigits(startPage)}',
                                      style: GoogleFonts.cairo(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: subColor,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 110),
                        itemCount: 30,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final juzNum = index + 1;
                          final startPage = _kJuzStartPages[index];
                          final nextStart = index < 29
                              ? _kJuzStartPages[index + 1]
                              : quran.totalPagesCount + 1;
                          final hizb1 = index * 2 + 1;
                          final hizb2 = index * 2 + 2;
                          final hizb2Page = startPage + ((nextStart - startPage) ~/ 2);

                          return Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: cardColor,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: textColor.withValues(alpha: 0.08),
                              ),
                            ),
                            child: Column(
                              children: [
                                InkWell(
                                  borderRadius: BorderRadius.circular(12),
                                  onTap: () => _openPage(startPage),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 38,
                                        height: 38,
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          color: primary.withValues(alpha: 0.16),
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        child: Text(
                                          _toArabicDigits(juzNum),
                                          style: GoogleFonts.amiri(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                            color: primary,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Text(
                                          'الجزء ${_toArabicDigits(juzNum)}',
                                          style: GoogleFonts.amiri(
                                            fontSize: 20,
                                            fontWeight: FontWeight.bold,
                                            color: textColor,
                                          ),
                                        ),
                                      ),
                                      Text(
                                        'ص ${_toArabicDigits(startPage)}',
                                        style: GoogleFonts.cairo(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: subColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    Expanded(
                                      child: OutlinedButton(
                                        onPressed: () => _openPage(startPage),
                                        style: OutlinedButton.styleFrom(
                                          side: BorderSide(color: primary.withValues(alpha: 0.35)),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(10),
                                          ),
                                          padding: const EdgeInsets.symmetric(vertical: 6),
                                        ),
                                        child: Text(
                                          'الحزب ${_toArabicDigits(hizb1)} (ص ${_toArabicDigits(startPage)})',
                                          style: GoogleFonts.cairo(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: textColor,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: OutlinedButton(
                                        onPressed: () => _openPage(hizb2Page),
                                        style: OutlinedButton.styleFrom(
                                          side: BorderSide(color: primary.withValues(alpha: 0.35)),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(10),
                                          ),
                                          padding: const EdgeInsets.symmetric(vertical: 6),
                                        ),
                                        child: Text(
                                          'الحزب ${_toArabicDigits(hizb2)} (ص ${_toArabicDigits(hizb2Page)})',
                                          style: GoogleFonts.cairo(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: textColor,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MushafReaderScreen extends StatefulWidget {
  final int initialPage;
  const _MushafReaderScreen({required this.initialPage});

  @override
  State<_MushafReaderScreen> createState() => _MushafReaderScreenState();
}

class _MushafReaderScreenState extends State<_MushafReaderScreen> {
  late PageController _pageController;
  late int _currentPage;
  int? _bookmarkedPage;
  bool _darkMushaf = true;
  bool _showChrome = false;
  String _bannerTheme = 'gold';
  Offset? _pointerDownPos;
  DateTime? _pointerDownTime;

  @override
  void initState() {
    super.initState();
    _currentPage = widget.initialPage.clamp(1, quran.totalPagesCount);
    _pageController = PageController(initialPage: _currentPage - 1);
    _loadPrefs();
  }

  bool _syncedInitialSpread = false;

  bool _isTwoPageLayout(BuildContext ctx) {
    final sz = MediaQuery.of(ctx).size;
    return sz.width >= 700 && sz.width > sz.height;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_syncedInitialSpread) {
      _syncedInitialSpread = true;
      if (_isTwoPageLayout(context)) {
        _pageController.dispose();
        _pageController = PageController(initialPage: (_currentPage - 1) ~/ 2);
      }
    }
  }

  Future<void> _loadPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() {
        _bookmarkedPage = prefs.getInt('quran_bookmark_page');
        _darkMushaf = prefs.getBool('quran_dark_mode') ?? true;
        _bannerTheme = prefs.getString('quran_banner_theme') ?? 'gold';
      });
    }
  }

  Color _rosetteAccent(String themeKey, bool isDark) {
    switch (themeKey) {
      case 'brown':
        return isDark ? const Color(0xFFC9827B) : const Color(0xFF6E2B26);
      case 'green':
        return isDark ? const Color(0xFF5EC48F) : const Color(0xFF1E7A4B);
      default:
        return isDark ? const Color(0xFFD9B372) : const Color(0xFFB08446);
    }
  }

  String _bannerAsset(String themeKey) {
    switch (themeKey) {
      case 'brown':
        return 'assets/quran/banner_brown.png';
      case 'green':
        return 'assets/quran/banner_green.png';
      default:
        return 'assets/quran/banner_gold.png';
    }
  }

  Color _bannerTextColor(String themeKey) {
    switch (themeKey) {
      case 'brown':
        return const Color(0xFF3A1514);
      case 'green':
        return const Color(0xFF0F3A24);
      default:
        return const Color(0xFF3B2812);
    }
  }

  Future<void> _selectBannerTheme(String themeKey) async {
    setState(() => _bannerTheme = themeKey);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('quran_banner_theme', themeKey);
  }

  Future<void> _toggleDarkMode() async {
    final next = !_darkMushaf;
    setState(() => _darkMushaf = next);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('quran_dark_mode', next);
  }

  Future<void> _toggleBookmark() async {
    final prefs = await SharedPreferences.getInstance();
    if (_bookmarkedPage == _currentPage) {
      await prefs.remove('quran_bookmark_page');
      setState(() => _bookmarkedPage = null);
    } else {
      await prefs.setInt('quran_bookmark_page', _currentPage);
      setState(() => _bookmarkedPage = _currentPage);
    }
  }

  Widget _buildOrnateBanner(int surahNumber) {
    final code = surahNumber.toString().padLeft(3, '0');
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: AspectRatio(
        aspectRatio: 8.33,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Transform.scale(
                scale: 1.03,
                child: Image.asset(
                  _bannerAsset(_bannerTheme),
                  fit: BoxFit.fill,
                  filterQuality: FilterQuality.high,
                ),
              ),
              Center(
                child: FractionallySizedBox(
                  widthFactor: 0.40,
                  heightFactor: 0.66,
                  child: FittedBox(
                    fit: BoxFit.contain,
                    child: RichText(
                      textDirection: TextDirection.rtl,
                      text: TextSpan(
                        style: TextStyle(
                          fontFamily: 'SurahNames',
                          fontSize: 28,
                          height: 1.0,
                          fontFeatures: const [
                            ui.FontFeature.enable('liga'),
                            ui.FontFeature.enable('calt'),
                          ],
                          color: _bannerTextColor(_bannerTheme),
                        ),
                        children: [
                          const TextSpan(text: 'surah'),
                          const TextSpan(text: '\u200F'),
                          TextSpan(text: code),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildThemeDot(String key, Color color, String tooltip) {
    final selected = _bannerTheme == key;
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        onTap: () => _selectBannerTheme(key),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: selected ? 24 : 20,
          height: selected ? 24 : 20,
          margin: const EdgeInsets.symmetric(horizontal: 3),
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(
              color: selected ? Colors.white : Colors.white.withValues(alpha: 0.35),
              width: selected ? 2.5 : 1.2,
            ),
            boxShadow: selected
                ? [BoxShadow(color: color.withValues(alpha: 0.6), blurRadius: 6)]
                : null,
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bgColor = _darkMushaf ? const Color(0xFF141414) : const Color(0xFFFDFBF7);
    final inkColor = _darkMushaf ? const Color(0xFFEFEFEF) : const Color(0xFF111111);
    final barBg = _darkMushaf
        ? const Color(0xFF1E1E1E).withValues(alpha: 0.92)
        : const Color(0xFFF5EFE3).withValues(alpha: 0.94);
    final iconColor = _darkMushaf ? const Color(0xFFEFEFEF) : const Color(0xFF222222);
    final metaColor = _darkMushaf
        ? const Color(0xFF9E9E9E)
        : const Color(0xFF8A7559);
    final accentColor = _rosetteAccent(_bannerTheme, _darkMushaf);
    final isBookmarked = _bookmarkedPage == _currentPage;
    final currentJuz = _juzForPage(_currentPage);

    final qcfTheme = qcf.QcfThemeData(
      pageBackgroundColor: bgColor,
      verseTextColor: inkColor,
      basmalaColor: inkColor,
      verseNumberColor: accentColor,
      headerTextColor: _bannerTextColor(_bannerTheme),
      customHeaderBuilder: _buildOrnateBanner,
    );

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: bgColor,
        body: Stack(
          children: [
            Listener(
              behavior: HitTestBehavior.translucent,
              onPointerDown: (e) {
                _pointerDownPos = e.position;
                _pointerDownTime = DateTime.now();
              },
              onPointerUp: (e) {
                if (_pointerDownPos != null && _pointerDownTime != null) {
                  final dist = (e.position - _pointerDownPos!).distance;
                  final ms = DateTime.now().difference(_pointerDownTime!).inMilliseconds;
                  if (dist < 14 && ms < 350) {
                    setState(() => _showChrome = !_showChrome);
                  }
                }
                _pointerDownPos = null;
                _pointerDownTime = null;
              },
              child: SafeArea(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: (MediaQuery.of(context).size.width >= 700 && MediaQuery.of(context).size.width > MediaQuery.of(context).size.height)
                      ? (quran.totalPagesCount / 2).ceil()
                      : quran.totalPagesCount,
                  onPageChanged: (i) {
                    final two = MediaQuery.of(context).size.width >= 700 && MediaQuery.of(context).size.width > MediaQuery.of(context).size.height;
                    setState(() => _currentPage = two ? (i * 2 + 1) : (i + 1));
                  },
                  itemBuilder: (context, index) {
                    final isTwoPage = MediaQuery.of(context).size.width >= 700 && MediaQuery.of(context).size.width > MediaQuery.of(context).size.height;
                    Widget buildOnePage(int pNum) {
                      final pd = quran.getPageData(pNum);
                      final jz = _juzForPage(pNum);
                      final sn = pd.map((e) => quran.getSurahNameArabic(e['surah'] as int)).toSet().join(' و');
                      final hz = _hizbLabelForPage(pNum);
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                        child: Column(
                          children: [
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(_juzLabel(jz), style: GoogleFonts.cairo(fontSize: 12, fontWeight: FontWeight.w600, color: metaColor)),
                                  Text(sn, style: GoogleFonts.cairo(fontSize: 12, fontWeight: FontWeight.w600, color: metaColor)),
                                ],
                              ),
                            ),
                            Expanded(
                              child: SizedBox.expand(
                                child: MediaQuery(
                                  data: MediaQuery.of(context).copyWith(textScaler: TextScaler.noScaling),
                                  child: FittedBox(
                                    fit: BoxFit.contain,
                                    child: SizedBox(
  width: 378,
  height: 724,
  child: OverflowBox(
    minWidth: 392,
    maxWidth: 392,
    minHeight: 720,
    maxHeight: 720,
    child: IgnorePointer(child: ScrollConfiguration(
      behavior: ScrollConfiguration.of(context).copyWith(
        scrollbars: false,
        physics: const NeverScrollableScrollPhysics(),
      ),
      child: MediaQuery(
  data: MediaQuery.of(context).copyWith(
    size: const Size(392, 720),
    textScaler: TextScaler.noScaling,
  ),
  child: SizedBox(
                                      width: 392,
                                      child: qcf.QcfPage(h: 0.86, pageNumber: pNum, theme: qcfTheme),
                                    ),
),
    )),
  ),
),
                                  ),
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(8, 2, 8, 2),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(hz, style: GoogleFonts.cairo(fontSize: 11, fontWeight: FontWeight.w600, color: metaColor)),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 1),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(color: accentColor.withValues(alpha: 0.55)),
                                    ),
                                    child: Text(_toArabicDigits(pNum), style: GoogleFonts.amiri(fontSize: 14, fontWeight: FontWeight.bold, color: metaColor)),
                                  ),
                                  const SizedBox(width: 48),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    }
                    if (isTwoPage) {
                      final rightP = index * 2 + 1;
                      final leftP = rightP + 1;
                      return Row(
                        children: [
                          Expanded(child: buildOnePage(rightP)),
                          Container(
                            width: 8,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.black.withValues(alpha: _darkMushaf ? 0.45 : 0.12),
                                  Colors.transparent,
                                  Colors.black.withValues(alpha: _darkMushaf ? 0.45 : 0.12),
                                ],
                              ),
                            ),
                          ),
                          Expanded(child: leftP <= quran.totalPagesCount ? buildOnePage(leftP) : const SizedBox.shrink()),
                        ],
                      );
                    }
                    final pageNum = index + 1;
                    final pageData = quran.getPageData(pageNum);
                    final juz = _juzForPage(pageNum);
                    final surahNames = pageData
                        .map((e) => quran.getSurahNameArabic(e['surah'] as int))
                        .toSet()
                        .join(' و');
                    final hizbText = _hizbLabelForPage(pageNum);

                    return LayoutBuilder(
                      builder: (context, constraints) {
                        final maxPageWidth = math.min(
                          constraints.maxWidth,
                          constraints.maxWidth,
                        );
                        return Center(
                          child: SizedBox(
                            width: maxPageWidth,
                            height: constraints.maxHeight,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                              child: Column(
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          _juzLabel(juz),
                                          style: GoogleFonts.cairo(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: metaColor,
                                          ),
                                        ),
                                        Text(
                                          surahNames,
                                          style: GoogleFonts.cairo(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: metaColor,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Expanded(
                                    child: SizedBox.expand(
                                      child: MediaQuery(
                                        data: MediaQuery.of(context).copyWith(
                                          textScaler: TextScaler.noScaling,
                                        ),
                                        child: FittedBox(
                                          fit: BoxFit.contain,
                                          child: SizedBox(
  width: 378,
  height: 724,
  child: OverflowBox(
    minWidth: 392,
    maxWidth: 392,
    minHeight: 720,
    maxHeight: 720,
    child: IgnorePointer(child: ScrollConfiguration(
      behavior: ScrollConfiguration.of(context).copyWith(
        scrollbars: false,
        physics: const NeverScrollableScrollPhysics(),
      ),
      child: MediaQuery(
  data: MediaQuery.of(context).copyWith(
    size: const Size(392, 720),
    textScaler: TextScaler.noScaling,
  ),
  child: SizedBox(
                                            width: 392,
                                            child: qcf.QcfPage(h: 0.86, 
                                              pageNumber: pageNum,
                                              theme: qcfTheme,
                                            ),
                                          ),
),
    )),
  ),
),
                                        ),
                                      ),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.fromLTRB(6, 2, 6, 2),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          hizbText,
                                          style: GoogleFonts.cairo(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            color: metaColor,
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 14,
                                            vertical: 1,
                                          ),
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(14),
                                            border: Border.all(
                                              color: accentColor.withValues(alpha: 0.55),
                                            ),
                                          ),
                                          child: Text(
                                            _toArabicDigits(pageNum),
                                            style: GoogleFonts.amiri(
                                              fontSize: 14,
                                              fontWeight: FontWeight.bold,
                                              color: metaColor,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 48),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ),

            if (isBookmarked)
              Positioned(
                top: MediaQuery.of(context).padding.top,
                left: 24,
                child: const Icon(
                  Icons.bookmark,
                  color: Color(0xFFD9383A),
                  size: 32,
                ),
              ),

            AnimatedPositioned(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOut,
              top: _showChrome ? 0 : -140,
              left: 0,
              right: 0,
              child: ClipRect(
                child: BackdropFilter(
                  filter: ui.ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                  child: Container(
                    color: barBg,
                    padding: EdgeInsets.fromLTRB(
                      8,
                      MediaQuery.of(context).padding.top + 4,
                      8,
                      8,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            IconButton(
                              icon: Icon(Icons.arrow_back, color: iconColor),
                              onPressed: () => Navigator.of(context).pop(),
                            ),
                            Expanded(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    _juzLabel(currentJuz),
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.cairo(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: iconColor,
                                    ),
                                  ),
                                  Text(
                                    _hizbLabelForPage(_currentPage),
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.cairo(
                                      fontSize: 11,
                                      color: metaColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: 'المظهر الفاتح / الداكن',
                              icon: Icon(
                                _darkMushaf
                                    ? Icons.light_mode_outlined
                                    : Icons.dark_mode_outlined,
                                color: iconColor,
                              ),
                              onPressed: _toggleDarkMode,
                            ),
                            IconButton(
                              tooltip: 'حفظ علامة',
                              icon: Icon(
                                isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                                color: isBookmarked ? const Color(0xFFD9383A) : iconColor,
                              ),
                              onPressed: _toggleBookmark,
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'لون الزخرفة:',
                              style: GoogleFonts.cairo(
                                fontSize: 11,
                                color: metaColor,
                              ),
                            ),
                            const SizedBox(width: 8),
                            _buildThemeDot('gold', const Color(0xFFD5B176), 'ذهبي'),
                            _buildThemeDot('brown', const Color(0xFF6B2A26), 'بني'),
                            _buildThemeDot('green', const Color(0xFF1F8A55), 'أخضر'),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            AnimatedPositioned(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOut,
              bottom: _showChrome ? 16 : -120,
              left: 16,
              right: 16,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: BackdropFilter(
                  filter: ui.ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                  child: Container(
                    color: barBg,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    child: Row(
                      children: [
                        Text(
                          'ص ${_toArabicDigits(_currentPage)}',
                          style: GoogleFonts.cairo(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: iconColor,
                          ),
                        ),
                        Expanded(
                          child: Slider(
                            value: _currentPage.toDouble(),
                            min: 1,
                            max: quran.totalPagesCount.toDouble(),
                            activeColor: accentColor,
                            onChanged: (v) {
                              final target = v.round();
                              setState(() => _currentPage = target);
                              _pageController.jumpToPage(_isTwoPageLayout(context) ? (target - 1) ~/ 2 : (target - 1));
                            },
                          ),
                        ),
                        Text(
                          '٦٠٤',
                          style: GoogleFonts.cairo(
                            fontSize: 12,
                            color: metaColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
