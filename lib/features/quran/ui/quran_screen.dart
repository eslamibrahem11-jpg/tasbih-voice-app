import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mushaf_text/mushaf_text.dart' as mushaf;
import 'package:quran/quran.dart' as quran;
import 'package:shared_preferences/shared_preferences.dart';

String _toArabicDigits(int number) {
  const digits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
  return number.toString().split('').map((c) {
    final i = int.tryParse(c);
    return i == null ? c : digits[i];
  }).join();
}

class QuranScreen extends ConsumerStatefulWidget {
  const QuranScreen({super.key});

  @override
  ConsumerState<QuranScreen> createState() => _QuranScreenState();
}

class _QuranScreenState extends ConsumerState<QuranScreen> {
  String _query = '';
  int? _bookmarkedPage;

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
                child: ListView.separated(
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
  bool _showChrome = true;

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
        ? const Color(0xFF1E1E1E).withValues(alpha: 0.90)
        : const Color(0xFFF5EFE3).withValues(alpha: 0.92);
    final iconColor = _darkMushaf ? const Color(0xFFEFEFEF) : const Color(0xFF222222);
    final metaColor = _darkMushaf
        ? const Color(0xFF9A9A9A)
        : const Color(0xFF8A7559);
    final isBookmarked = _bookmarkedPage == _currentPage;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: bgColor,
        body: Stack(
          children: [
            GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: () => setState(() => _showChrome = !_showChrome),
              child: SafeArea(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: quran.totalPagesCount,
                  onPageChanged: (i) => setState(() => _currentPage = i + 1),
                  itemBuilder: (context, index) {
                    final pageNum = index + 1;
                    final pageData = quran.getPageData(pageNum);
                    final firstSurah = pageData.isNotEmpty
                        ? (pageData.first['surah'] as int)
                        : 1;
                    final firstStart = pageData.isNotEmpty
                        ? (pageData.first['start'] as int)
                        : 1;
                    final juz = quran.getJuzNumber(firstSurah, firstStart);
                    final surahNames = pageData
                        .map((e) => quran.getSurahNameArabic(e['surah'] as int))
                        .toSet()
                        .join(' و');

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
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          'الجزء ${_toArabicDigits(juz)}',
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
                                    padding: const EdgeInsets.only(top: 4, bottom: 2),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 2,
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
              top: _showChrome ? 0 : -110,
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
                          child: Text(
                            'مصحف المدينة النبوية',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.cairo(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: iconColor,
                            ),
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
              bottom: _showChrome ? 16 : -110,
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
