import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:quran/quran.dart' as quran;
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/theme/app_theme.dart';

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
                        ? 'صفحة $_bookmarkedPage'
                        : 'افتح المصحف',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Continue Reading Ribbon Card (Ayah-style)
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
                                'صفحة $_bookmarkedPage من 604',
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

            // 114 Surahs Index jumping directly to exact Mushaf page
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
                          '$n',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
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
                        '${isMakki ? "مكية" : "مدنية"} • $verses آية',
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
                          'ص $startPage',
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
  double _fontSize = 24;
  bool _warmPaperMode = true; // Signature Ayah warm cream Mushaf paper!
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
    if (!mounted) return;
    setState(() {
      _fontSize = prefs.getDouble('quran_font_size') ?? 24;
      _bookmarkedPage = prefs.getInt('quran_bookmark_page');
      _warmPaperMode = prefs.getBool('quran_warm_paper') ?? true;
    });
  }

  Future<void> _changeFont(double delta) async {
    final next = (_fontSize + delta).clamp(18.0, 38.0);
    setState(() => _fontSize = next);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('quran_font_size', next);
  }

  Future<void> _togglePaperMode() async {
    final next = !_warmPaperMode;
    setState(() => _warmPaperMode = next);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('quran_warm_paper', next);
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
          SnackBar(content: Text('تم وضع الفاصل المرجعي عند صفحة $_currentPage')),
        );
      }
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Widget _buildSingleMushafPage(int pageNumber, AppThemePreset theme) {
    final sections = quran.getPageData(pageNumber);
    final firstSec = sections.isNotEmpty
        ? sections.first as Map<dynamic, dynamic>
        : {'surah': 1, 'start': 1, 'end': 7};
    final headerSurah = firstSec['surah'] as int;
    final headerVerse = firstSec['start'] as int;
    final juz = quran.getJuzNumber(headerSurah, headerVerse);

    final bgColor = _warmPaperMode ? const Color(0xFFFBF6EA) : const Color(0xFF0E1418);
    final textColor = _warmPaperMode ? const Color(0xFF1F1B16) : const Color(0xFFECE6D8);
    final frameColor = _warmPaperMode ? const Color(0xFFB5944D) : theme.accent;
    final isBookmarked = _bookmarkedPage == pageNumber;

    return Container(
      color: bgColor,
      child: Stack(
        children: [
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 10, 18, 12),
              child: Column(
                children: [
                  // Top Ayah-style Surah & Juz header bar
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'سورة ${quran.getSurahNameArabic(headerSurah)}',
                          style: GoogleFonts.amiri(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: frameColor,
                          ),
                        ),
                        Text(
                          'الجزء $juz',
                          style: GoogleFonts.amiri(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: frameColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Divider(color: frameColor.withValues(alpha: 0.35), height: 8),

                  // Mushaf page verses
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(vertical: 8),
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
                              // Ornamental Surah Header Banner whenever a new Surah begins on this page
                              if (start == 1) ...[
                                const SizedBox(height: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 8,
                                    horizontal: 16,
                                  ),
                                  decoration: BoxDecoration(
                                    color: frameColor.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: frameColor.withValues(alpha: 0.55),
                                      width: 1.2,
                                    ),
                                  ),
                                  child: Text(
                                    'سورة ${quran.getSurahNameArabic(surah)}',
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.amiri(
                                      fontSize: 22,
                                      fontWeight: FontWeight.w700,
                                      color: textColor,
                                    ),
                                  ),
                                ),
                                if (surah != 1 && surah != 9) ...[
                                  const SizedBox(height: 8),
                                  Text(
                                    quran.basmala,
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.amiri(
                                      fontSize: _fontSize,
                                      fontWeight: FontWeight.bold,
                                      color: frameColor,
                                      height: 1.6,
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 6),
                              ],
                              Directionality(
                                textDirection: TextDirection.rtl,
                                child: Text(
                                  buf.toString(),
                                  textAlign: TextAlign.justify,
                                  style: GoogleFonts.amiri(
                                    fontSize: _fontSize,
                                    height: 2.0,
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

                  // Bottom page number pill
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      '— $pageNumber —',
                      style: GoogleFonts.amiri(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: frameColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Classic Red Ribbon Bookmark tucked at top-left when this page is bookmarked
          if (isBookmarked)
            const Positioned(
              top: 0,
              left: 24,
              child: Icon(
                Icons.bookmark_rounded,
                color: Color(0xFFB91C1C),
                size: 42,
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(themeControllerProvider);
    final isBookmarked = _bookmarkedPage == _currentPage;

    return Scaffold(
      backgroundColor:
          _warmPaperMode ? const Color(0xFFFBF6EA) : const Color(0xFF0E1418),
      body: Stack(
        children: [
          // RTL Page-by-Page Swipe across all 604 Mushaf pages
          GestureDetector(
            onTap: () => setState(() => _showChrome = !_showChrome),
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: PageView.builder(
                controller: _pageController,
                itemCount: quran.totalPagesCount,
                onPageChanged: (idx) =>
                    setState(() => _currentPage = idx + 1),
                itemBuilder: (_, idx) =>
                    _buildSingleMushafPage(idx + 1, theme),
              ),
            ),
          ),

          // Floating Ayah-style Clean Top Toolbar (tap screen to hide/show)
          if (_showChrome)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: EdgeInsets.only(
                  top: MediaQuery.of(context).padding.top + 4,
                  left: 8,
                  right: 8,
                  bottom: 6,
                ),
                decoration: BoxDecoration(
                  color: (_warmPaperMode
                          ? const Color(0xFFF3EAD5)
                          : const Color(0xFF141D22))
                      .withValues(alpha: 0.96),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.12),
                      blurRadius: 10,
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: Icon(
                        Icons.arrow_back_rounded,
                        color: _warmPaperMode ? Colors.black87 : Colors.white,
                      ),
                      onPressed: () => Navigator.pop(context),
                    ),
                    Row(
                      children: [
                        IconButton(
                          tooltip: 'تصغير الخط',
                          icon: Icon(
                            Icons.text_decrease_rounded,
                            color: _warmPaperMode ? Colors.black87 : Colors.white,
                          ),
                          onPressed: () => _changeFont(-2),
                        ),
                        IconButton(
                          tooltip: 'تكبير الخط',
                          icon: Icon(
                            Icons.text_increase_rounded,
                            color: _warmPaperMode ? Colors.black87 : Colors.white,
                          ),
                          onPressed: () => _changeFont(2),
                        ),
                        IconButton(
                          tooltip: _warmPaperMode ? 'الوضع الليلي' : 'ورق المصحف',
                          icon: Icon(
                            _warmPaperMode
                                ? Icons.dark_mode_rounded
                                : Icons.wb_sunny_rounded,
                            color: _warmPaperMode
                                ? const Color(0xFF8A6A28)
                                : Colors.amber,
                          ),
                          onPressed: _togglePaperMode,
                        ),
                        IconButton(
                          tooltip: 'الفاصل المرجعي',
                          icon: Icon(
                            isBookmarked
                                ? Icons.bookmark_rounded
                                : Icons.bookmark_border_rounded,
                            color: isBookmarked
                                ? const Color(0xFFB91C1C)
                                : (_warmPaperMode ? Colors.black87 : Colors.white),
                          ),
                          onPressed: _toggleBookmark,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
