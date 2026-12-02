import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:quran/quran.dart' as quran;
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/theme/app_theme.dart';

String _toArabicDigits(int number) {
  const western = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
  const eastern = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
  var str = number.toString();
  for (var i = 0; i < 10; i++) {
    str = str.replaceAll(western[i], eastern[i]);
  }
  return str;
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
        builder: (_) => _MushafPageReader(initialPage: pageNumber),
      ),
    );
    _loadBookmark();
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);
    final theme = ref.watch(themeControllerProvider);

    final surahs = List.generate(quran.totalSurahCount, (i) => i + 1).where((n) {
      final q = _query.trim().toLowerCase();
      if (q.isEmpty) return true;
      return quran.getSurahNameArabic(n).contains(q) ||
          quran.getSurahName(n).toLowerCase().contains(q) ||
          n.toString() == q;
    }).toList();

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  S.tr(lang, 'quran_title'),
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                FilledButton.tonalIcon(
                  onPressed: () => _openPage(_bookmarkedPage ?? 1),
                  icon: const Icon(Icons.menu_book_rounded, size: 18),
                  label: Text(
                    _bookmarkedPage != null
                        ? 'صفحة ${_toArabicDigits(_bookmarkedPage!)}'
                        : 'افتح المصحف',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Continue Reading Bookmark Card
            if (_bookmarkedPage != null) ...[
              InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () => _openPage(_bookmarkedPage!),
                child: Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: theme.accent.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: theme.accent.withValues(alpha: 0.45),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.bookmark_rounded,
                              color: Color(0xFFB91C1C), size: 26),
                          const SizedBox(width: 10),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'متابعة القراءة (الفاصل المرجعي)',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: theme.accent,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                'صفحة ${_toArabicDigits(_bookmarkedPage!)} من ٦٠٤',
                                style: GoogleFonts.amiri(
                                  fontSize: 19,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      Icon(Icons.arrow_forward_ios_rounded,
                          size: 16, color: theme.accent),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],

            // Instant Search Field
            TextField(
              decoration: InputDecoration(
                hintText: 'ابحث باسم السورة أو رقمها...',
                prefixIcon: const Icon(Icons.search_rounded),
                filled: true,
                fillColor: theme.cardColor.withValues(alpha: 0.6),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
            const SizedBox(height: 12),

            // 114 Surahs List
            Expanded(
              child: ListView.builder(
                itemCount: surahs.length,
                itemBuilder: (context, index) {
                  final n = surahs[index];
                  final arName = quran.getSurahNameArabic(n);
                  final verses = quran.getVerseCount(n);
                  final isMakki = quran.getPlaceOfRevelation(n) == 'Makkah';
                  final startPage = quran.getPageNumber(n, 1);

                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      onTap: () => _openPage(startPage),
                      leading: CircleAvatar(
                        backgroundColor: theme.primary.withValues(alpha: 0.16),
                        foregroundColor: theme.primary,
                        child: Text(
                          _toArabicDigits(n),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      title: Text(
                        'سورة $arName',
                        style: GoogleFonts.amiri(
                          fontSize: 21,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      subtitle: Text(
                        '${isMakki ? "مكية" : "مدنية"} • ${_toArabicDigits(verses)} آية',
                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: theme.accent.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          'ص ${_toArabicDigits(startPage)}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: theme.accent,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MushafPageReader extends ConsumerStatefulWidget {
  final int initialPage;

  const _MushafPageReader({required this.initialPage});

  @override
  ConsumerState<_MushafPageReader> createState() => _MushafPageReaderState();
}

class _MushafPageReaderState extends ConsumerState<_MushafPageReader> {
  late PageController _pageController;
  late int _currentPage;
  int? _bookmarkedPage;
  double _fontSize = 23.5;
  bool _darkMushaf = true;
  bool _showChrome = false; // Opens clean & distraction-free like Ayah!

  @override
  void initState() {
    super.initState();
    _currentPage = widget.initialPage.clamp(1, quran.totalPagesCount);
    _pageController = PageController(initialPage: _currentPage - 1);
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _fontSize = prefs.getDouble('quran_font_size') ?? 23.5;
      _bookmarkedPage = prefs.getInt('quran_bookmark_page');
      _darkMushaf = prefs.getBool('quran_dark_mushaf') ?? true;
    });
  }

  Future<void> _changeFont(double delta) async {
    final next = (_fontSize + delta).clamp(18.0, 34.0);
    setState(() => _fontSize = next);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('quran_font_size', next);
  }

  Future<void> _toggleMushafMode() async {
    final next = !_darkMushaf;
    setState(() => _darkMushaf = next);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('quran_dark_mushaf', next);
  }

  Future<void> _toggleBookmark() async {
    final prefs = await SharedPreferences.getInstance();
    if (_bookmarkedPage == _currentPage) {
      await prefs.remove('quran_bookmark_page');
      setState(() => _bookmarkedPage = null);
    } else {
      await prefs.setInt('quran_bookmark_page', _currentPage);
      setState(() => _bookmarkedPage = _currentPage);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'تم حفظ الفاصل المرجعي عند صفحة ${_toArabicDigits(_currentPage)}',
            ),
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Widget _buildMushafPage(int pageNumber) {
    final sections = quran.getPageData(pageNumber);
    final firstSec = sections.isNotEmpty
        ? sections.first as Map<dynamic, dynamic>
        : {'surah': 1, 'start': 1, 'end': 7};
    final firstSurah = firstSec['surah'] as int;
    final firstVerse = firstSec['start'] as int;
    final juz = quran.getJuzNumber(firstSurah, firstVerse);

    // Combine surah names if multiple surahs appear on the same page (e.g., "الإسراء والكهف")
    final uniqueSurahs = <int>[];
    for (final raw in sections) {
      final s = (raw as Map<dynamic, dynamic>)['surah'] as int;
      if (!uniqueSurahs.contains(s)) uniqueSurahs.add(s);
    }
    final surahHeaderLabel =
        uniqueSurahs.map((s) => quran.getSurahNameArabic(s)).join(' و');

    // Exact Ayah Dark & Light Mushaf palettes
    final bgColor =
        _darkMushaf ? const Color(0xFF141414) : const Color(0xFFFDFBF7);
    final textColor =
        _darkMushaf ? const Color(0xFFEFEFEF) : const Color(0xFF111111);
    final metaColor =
        _darkMushaf ? const Color(0xFF8C8C8C) : const Color(0xFFA6895B);
    final bannerBg =
        _darkMushaf ? const Color(0xFF1F1F1F) : const Color(0xFFF3EBDD);
    final bannerBorder =
        _darkMushaf ? const Color(0xFF3E3E3E) : const Color(0xFFC5A879);
    final isBookmarked = _bookmarkedPage == pageNumber;

    return Container(
      color: bgColor,
      child: Stack(
        children: [
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 10, 18, 10),
              child: Column(
                children: [
                  // Minimalist Ayah-style top metadata row (Juz on right, Surah(s) on left)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'الجزء ${_toArabicDigits(juz)}',
                          style: GoogleFonts.cairo(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: metaColor,
                          ),
                        ),
                        Text(
                          surahHeaderLabel,
                          style: GoogleFonts.cairo(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: metaColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Crisp Uthmani Mushaf Page Body
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: sections.map((raw) {
                          final sec = raw as Map<dynamic, dynamic>;
                          final surah = sec['surah'] as int;
                          final start = sec['start'] as int;
                          final end = sec['end'] as int;

                          final buf = StringBuffer();
                          for (var v = start; v <= end; v++) {
                            buf.write(
                              quran.getVerse(surah, v, verseEndSymbol: true),
                            );
                            buf.write(' ');
                          }

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (start == 1) ...[
                                const SizedBox(height: 6),
                                // Ornate Surah Name Banner (matching Ayah screenshot)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 8,
                                    horizontal: 18,
                                  ),
                                  decoration: BoxDecoration(
                                    color: bannerBg,
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: bannerBorder,
                                      width: 1.2,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Icon(Icons.auto_awesome,
                                          size: 16, color: bannerBorder),
                                      Text(
                                        'سُورَةُ ${quran.getSurahNameArabic(surah)}',
                                        textAlign: TextAlign.center,
                                        style: GoogleFonts.amiriQuran(
                                          fontSize: 22,
                                          color: textColor,
                                        ),
                                      ),
                                      Icon(Icons.auto_awesome,
                                          size: 16, color: bannerBorder),
                                    ],
                                  ),
                                ),
                                if (surah != 1 && surah != 9) ...[
                                  const SizedBox(height: 8),
                                  Text(
                                    quran.basmala,
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.amiriQuran(
                                      fontSize: _fontSize,
                                      color: textColor,
                                      height: 1.8,
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 4),
                              ],
                              Directionality(
                                textDirection: TextDirection.rtl,
                                child: Text(
                                  buf.toString(),
                                  textAlign: TextAlign.justify,
                                  style: GoogleFonts.amiriQuran(
                                    fontSize: _fontSize,
                                    height: 2.05,
                                    color: textColor,
                                  ),
                                ),
                              ),
                            ],
                          );
                        }).toList(),
                      ),
                    ),
                  ),

                  const SizedBox(height: 6),

                  // Bottom ornamental page number badge (Ayah-style pill)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: bannerBg,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: bannerBorder, width: 1),
                      ),
                      child: Text(
                        _toArabicDigits(pageNumber),
                        style: GoogleFonts.cairo(
                          fontSize: 12.5,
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

          // Red Ribbon Bookmark on bookmarked page
          if (isBookmarked)
            const Positioned(
              top: 0,
              left: 22,
              child: Icon(
                Icons.bookmark_rounded,
                color: Color(0xFFB91C1C),
                size: 40,
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isBookmarked = _bookmarkedPage == _currentPage;
    final glassBg = (_darkMushaf
            ? const Color(0xFF1C1C1E)
            : const Color(0xFFF6F1E6))
        .withValues(alpha: 0.88);
    final iconColor = _darkMushaf ? Colors.white : const Color(0xFF1F1B16);

    return Scaffold(
      backgroundColor:
          _darkMushaf ? const Color(0xFF141414) : const Color(0xFFFDFBF7),
      body: Stack(
        children: [
          // Smooth RTL swipe across all 604 Mushaf pages
          GestureDetector(
            onTap: () => setState(() => _showChrome = !_showChrome),
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: PageView.builder(
                controller: _pageController,
                itemCount: quran.totalPagesCount,
                onPageChanged: (idx) =>
                    setState(() => _currentPage = idx + 1),
                itemBuilder: (_, idx) => _buildMushafPage(idx + 1),
              ),
            ),
          ),

          // Floating Frosted-Glass Top Bar (appears on tap, matching Ayah video!)
          if (_showChrome)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: ClipRect(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                  child: Container(
                    padding: EdgeInsets.only(
                      top: MediaQuery.of(context).padding.top + 4,
                      left: 10,
                      right: 10,
                      bottom: 8,
                    ),
                    color: glassBg,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          icon: Icon(Icons.arrow_back_rounded, color: iconColor),
                          onPressed: () => Navigator.pop(context),
                        ),
                        Text(
                          'مصحف المدينة النبوية',
                          style: GoogleFonts.cairo(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: iconColor,
                          ),
                        ),
                        Row(
                          children: [
                            IconButton(
                              tooltip: _darkMushaf ? 'المظهر الفاتح' : 'المظهر الداكن',
                              icon: Icon(
                                _darkMushaf
                                    ? Icons.light_mode_rounded
                                    : Icons.dark_mode_rounded,
                                color: iconColor,
                              ),
                              onPressed: _toggleMushafMode,
                            ),
                            IconButton(
                              tooltip: 'الفاصل المرجعي',
                              icon: Icon(
                                isBookmarked
                                    ? Icons.bookmark_rounded
                                    : Icons.bookmark_border_rounded,
                                color: isBookmarked
                                    ? const Color(0xFFB91C1C)
                                    : iconColor,
                              ),
                              onPressed: _toggleBookmark,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

          // Floating Frosted-Glass Bottom Bar with Page Slider & Font Size (matching Ayah!)
          if (_showChrome)
            Positioned(
              left: 14,
              right: 14,
              bottom: MediaQuery.of(context).padding.bottom + 12,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: glassBg,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: iconColor.withValues(alpha: 0.12),
                      ),
                    ),
                    child: Row(
                      children: [
                        IconButton(
                          icon: Icon(Icons.text_decrease_rounded,
                              size: 20, color: iconColor),
                          onPressed: () => _changeFont(-1.5),
                        ),
                        Expanded(
                          child: Directionality(
                            textDirection: TextDirection.rtl,
                            child: Slider(
                              value: _currentPage.toDouble(),
                              min: 1,
                              max: quran.totalPagesCount.toDouble(),
                              onChanged: (v) {
                                final target = v.round();
                                setState(() => _currentPage = target);
                                _pageController.jumpToPage(target - 1);
                              },
                            ),
                          ),
                        ),
                        IconButton(
                          icon: Icon(Icons.text_increase_rounded,
                              size: 20, color: iconColor),
                          onPressed: () => _changeFont(1.5),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
