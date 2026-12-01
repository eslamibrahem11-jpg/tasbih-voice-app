class ArabicNormalizer {
  static final RegExp _diacritics = RegExp(
    r'[\u0610-\u061A\u064B-\u065F\u0670\u06D6-\u06ED\u0640]',
  );
  static final RegExp _punctuation = RegExp(r'[^\u0621-\u064A\s]');

  /// Removes Arabic diacritics, tatweel, and normalizes common letter variants
  /// so fast speech transcriptions match reliably.
  static String normalize(String input) {
    var text = input.replaceAll(_diacritics, '');
    text = text
        .replaceAll('أ', 'ا')
        .replaceAll('إ', 'ا')
        .replaceAll('آ', 'ا')
        .replaceAll('ى', 'ي')
        .replaceAll('ة', 'ه')
        .replaceAll('ؤ', 'و')
        .replaceAll('ئ', 'ي');
    text = text.replaceAll(_punctuation, ' ');
    return text.replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  /// Counts how many times any of the [variants] appear inside [rawTranscript].
  /// Also handles merged fast-speech words (e.g., "سبحانالله").
  static int countOccurrences(String rawTranscript, List<String> variants) {
    final normalized = normalize(rawTranscript);
    if (normalized.isEmpty) return 0;

    final compact = normalized.replaceAll(' ', '');
    var bestCount = 0;

    for (final variant in variants) {
      final normVariant = normalize(variant);
      if (normVariant.isEmpty) continue;

      final spacedMatches =
          RegExp(RegExp.escape(normVariant)).allMatches(normalized).length;

      final compactVariant = normVariant.replaceAll(' ', '');
      final compactMatches =
          RegExp(RegExp.escape(compactVariant)).allMatches(compact).length;

      final count = spacedMatches > compactMatches ? spacedMatches : compactMatches;
      if (count > bestCount) {
        bestCount = count;
      }
    }
    return bestCount;
  }
}
