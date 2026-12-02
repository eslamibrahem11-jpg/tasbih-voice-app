import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mushaf_text/mushaf_text.dart' as mushaf;
import 'package:quran/quran.dart' as quran;
import 'package:shared_preferences/shared_preferences.dart';

const List<String> _kJuzNames = [
  'الم',
  'سيقول',
  'تلك الرسل',
  'لن تنالوا',
  'والمحصنات',
  'لا يحب الله',
  'وإذا سمعوا',
  'ولو أننا',
  'قال الملأ',
  'واعلموا',
  'يعتذرون',
  'وما من دابة',
  'وما أبرئ',
  'ربما',
  'سبحان الذي',
  'قال ألم',
  'اقترب للناس',
  'قد أفلح',
  'وقال الذين',
  'أمن خلق',
  'اتل ما أوحي',
  'ومن يقنت',
  'وما لي',
  'فمن أظلم',
  'إليه يرد',
  'حم',
  'قال فما خطبكم',
  'قد سمع الله',
  'تبارك',
  'عمّ',
];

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

String _juzLabel(int juz) {
  final idx = (juz - 1).clamp(0, 29);
  return 'الجزء ${_toArabicDigits(juz)} • ${_kJuzNames[idx]}';
}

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
  int _tabIndex = 0; // 0 = السور, 1 = الأجزاء والأحزاب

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
                                          'الجزء ${_toArabicDigits(juzNum)} — ${_kJuzNames[index]}',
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
  bool _tajweed = false;
  bool _showChrome = false;
  Offset? _pointerDownPos;
  DateTime? _pointerDownTime;

  @override
  void initState() {
    super.initState();
    _currentPage = widget.initialPage.clamp(1, quran.totalPagesCount);
    _pageController = PageController(initialPage: _currentPage - 1);
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() {
        _bookmarkedPage = prefs.getInt('quran_bookmark_page');
        _darkMushaf = prefs.getBool('quran_dark_mode') ?? true;
        _tajweed = prefs.getBool('quran_tajweed_mode') ?? false;
      });
    }
  }

  Future<void> _toggleDarkMode() async {
    final next = !_darkMushaf;
    setState(() => _darkMushaf = next);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('quran_dark_mode', next);
  }

  Future<void> _toggleTajweed() async {
    final next = !_tajweed;
    setState(() => _tajweed = next);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('quran_tajweed_mode', next);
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

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = _darkMushaf ? mushaf.MushafColors.dark : mushaf.MushafColors.light;
    final bgColor = _darkMushaf ? const Color(0xFF141414) : const Color(0xFFFDFBF7);
    final barBg = _darkMushaf
        ? const Color(0xFF1E1E1E).withValues(alpha: 0.92)
        : const Color(0xFFF5EFE3).withValues(alpha: 0.94);
    final iconColor = _darkMushaf ? const Color(0xFFEFEFEF) : const Color(0xFF222222);
    final metaColor = _darkMushaf
        ? const Color(0xFF9E9E9E)
        : const Color(0xFF8A7559);
    final isBookmarked = _bookmarkedPage == _currentPage;
    final currentJuz = _juzForPage(_currentPage);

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
                  itemCount: quran.totalPagesCount,
                  onPageChanged: (i) => setState(() => _currentPage = i + 1),
                  itemBuilder: (context, index) {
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
                          constraints.maxHeight * 0.72,
                        );
                        return Center(
                          child: SizedBox(
                            width: maxPageWidth,
                            height: constraints.maxHeight,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              child: Column(
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 4,
                                    ),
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
                                    child: mushaf.MushafPage(
                                      page: pageNum,
                                      colors: colors,
                                      tajweed: _tajweed,
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.fromLTRB(6, 4, 6, 2),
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
                                              color: metaColor.withValues(alpha: 0.45),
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
              top: _showChrome ? 0 : -120,
              left: 0,
              right: 0,
              child: ClipRect(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                  child: Container(
                    color: barBg,
                    padding: EdgeInsets.fromLTRB(
                      8,
                      MediaQuery.of(context).padding.top + 4,
                      8,
                      8,
                    ),
                    child: Row(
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
                          tooltip: 'تلوين التجويد',
                          icon: Icon(
                            Icons.palette_outlined,
                            color: _tajweed ? const Color(0xFF2EA37B) : iconColor,
                          ),
                          onPressed: _toggleTajweed,
                        ),
                        IconButton(
                          tooltip: 'المظهر الفاتح / الداكن',
                          icon: Icon(
                            _darkMushaf ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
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
                  filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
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
                            activeColor: const Color(0xFF2EA37B),
                            onChanged: (v) {
                              final target = v.round();
                              setState(() => _currentPage = target);
                              _pageController.jumpToPage(target - 1);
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
