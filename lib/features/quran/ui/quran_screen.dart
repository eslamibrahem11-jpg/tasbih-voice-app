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
  int? _bookmarkedSurah;

  @override
  void initState() {
    super.initState();
    _loadBookmark();
  }

  Future<void> _loadBookmark() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() => _bookmarkedSurah = prefs.getInt('quran_bookmark_surah'));
    }
  }

  Future<void> _openSurah(int surahNumber) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => _SurahReaderScreen(surahNumber: surahNumber),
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
            Text(
              S.tr(lang, 'quran_title'),
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),

            // Continue Reading Bookmark Banner
            if (_bookmarkedSurah != null) ...[
              InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () => _openSurah(_bookmarkedSurah!),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
                          Icon(Icons.bookmark_rounded, color: theme.accent),
                          const SizedBox(width: 10),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'متابعة القراءة',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: theme.accent,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                'سورة ${quran.getSurahNameArabic(_bookmarkedSurah!)}',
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
                  final enName = quran.getSurahName(n);
                  final verses = quran.getVerseCount(n);
                  final isMakki = quran.getPlaceOfRevelation(n) == 'Makkah';
                  final isBookmarked = _bookmarkedSurah == n;

                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      onTap: () => _openSurah(n),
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
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      subtitle: Text(
                        '${isMakki ? "مكية" : "مدنية"} • $verses آية • $enName',
                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                      trailing: isBookmarked
                          ? Icon(Icons.bookmark_rounded, color: theme.accent)
                          : const Icon(Icons.chevron_right_rounded,
                              color: Colors.grey),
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

class _SurahReaderScreen extends ConsumerStatefulWidget {
  final int surahNumber;

  const _SurahReaderScreen({required this.surahNumber});

  @override
  ConsumerState<_SurahReaderScreen> createState() => _SurahReaderScreenState();
}

class _SurahReaderScreenState extends ConsumerState<_SurahReaderScreen> {
  late int _currentSurah;
  double _fontSize = 26;
  bool _isBookmarked = false;

  @override
  void initState() {
    super.initState();
    _currentSurah = widget.surahNumber;
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _fontSize = prefs.getDouble('quran_font_size') ?? 26;
      _isBookmarked = prefs.getInt('quran_bookmark_surah') == _currentSurah;
    });
  }

  Future<void> _changeFont(double delta) async {
    final next = (_fontSize + delta).clamp(18.0, 42.0);
    setState(() => _fontSize = next);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('quran_font_size', next);
  }

  Future<void> _toggleBookmark() async {
    final prefs = await SharedPreferences.getInstance();
    if (_isBookmarked) {
      await prefs.remove('quran_bookmark_surah');
      setState(() => _isBookmarked = false);
    } else {
      await prefs.setInt('quran_bookmark_surah', _currentSurah);
      setState(() => _isBookmarked = true);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'تم حفظ علامة القراءة عند سورة ${quran.getSurahNameArabic(_currentSurah)}',
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(themeControllerProvider);
    final verseCount = quran.getVerseCount(_currentSurah);
    final showBasmala = _currentSurah != 1 && _currentSurah != 9;

    final buffer = StringBuffer();
    for (var v = 1; v <= verseCount; v++) {
      buffer.write(quran.getVerse(_currentSurah, v, verseEndSymbol: true));
      buffer.write(' ');
    }

    return ThreeDBackground(
      preset: theme,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          title: Text(
            'سورة ${quran.getSurahNameArabic(_currentSurah)}',
            style: GoogleFonts.amiri(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          actions: [
            IconButton(
              tooltip: 'تصغير الخط',
              onPressed: () => _changeFont(-2),
              icon: const Icon(Icons.text_decrease_rounded),
            ),
            IconButton(
              tooltip: 'تكبير الخط',
              onPressed: () => _changeFont(2),
              icon: const Icon(Icons.text_increase_rounded),
            ),
            IconButton(
              tooltip: 'حفظ علامة القراءة',
              onPressed: _toggleBookmark,
              icon: Icon(
                _isBookmarked
                    ? Icons.bookmark_rounded
                    : Icons.bookmark_border_rounded,
                color: _isBookmarked ? theme.accent : null,
              ),
            ),
          ],
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(22, 12, 22, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (showBasmala) ...[
                  Text(
                    quran.basmala,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.amiri(
                      fontSize: _fontSize + 2,
                      fontWeight: FontWeight.bold,
                      color: theme.accent,
                      height: 1.8,
                    ),
                  ),
                  const SizedBox(height: 14),
                ],
                Directionality(
                  textDirection: TextDirection.rtl,
                  child: SelectableText(
                    buffer.toString(),
                    textAlign: TextAlign.justify,
                    style: GoogleFonts.amiri(
                      fontSize: _fontSize,
                      height: 2.05,
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    if (_currentSurah > 1)
                      OutlinedButton.icon(
                        onPressed: () {
                          setState(() => _currentSurah--);
                          _loadPrefs();
                        },
                        icon: const Icon(Icons.arrow_back_rounded, size: 18),
                        label: Text(
                          quran.getSurahNameArabic(_currentSurah - 1),
                        ),
                      )
                    else
                      const SizedBox.shrink(),
                    if (_currentSurah < quran.totalSurahCount)
                      FilledButton.tonalIcon(
                        onPressed: () {
                          setState(() => _currentSurah++);
                          _loadPrefs();
                        },
                        icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                        label: Text(
                          quran.getSurahNameArabic(_currentSurah + 1),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
