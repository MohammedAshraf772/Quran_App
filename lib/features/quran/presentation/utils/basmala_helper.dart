import '../../data/models/ayah_model.dart';

class BasmalaHelper {
  static const String defaultBasmala = 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ';

  static final RegExp _marks = RegExp(
    r'[\u0610-\u061A\u064B-\u065F\u0670\u06D6-\u06ED\u0640\u200C-\u200F\u0600-\u0605\u06DD\u06DE\u06E9\u06E4]',
  );

  static bool shouldShowBar({
    required int surahNumber,
    required int pageNumber,
    required List<AyahModel> ayahs,
    bool isSurahStart = false,
  }) {
    if (surahNumber == 9) return false;
    if (surahNumber == 1 || surahNumber == 2) return true;
    if (isSurahStart) return true;
    return ayahs.isNotEmpty && ayahs.first.numberInSurah == 1;
  }

  static bool shouldSkipAyah({
    required AyahModel ayah,
    required int surahNumber,
    required int indexInPage,
  }) {
    return surahNumber == 1 && indexInPage == 0 && ayah.numberInSurah == 1;
  }

  static String _simplify(String text) {
    return text
        .replaceAll(_marks, '')
        .replaceAll(RegExp(r'[ٱأإآء]'), 'ا')
        .replaceAll('ى', 'ي')
        .replaceAll('ة', 'ه')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  static String ayahTextForDisplay({
    required AyahModel ayah,
    required int surahNumber,
    required int indexInPage,
  }) {
    final raw = ayah.text.trim();
    if (raw.isEmpty || surahNumber == 1 || surahNumber == 9) return raw;
    if (indexInPage != 0 || ayah.numberInSurah != 1) return raw;

    final tokens = raw.split(RegExp(r'\s+'));
    if (tokens.length <= 4) return raw;

    for (final count in [4, 5]) {
      if (tokens.length <= count) continue;
      final sample = _simplify(tokens.take(count).join(' '));
      if (sample.contains('بسم') &&
          sample.contains('الله') &&
          sample.contains('الرحمن') &&
          sample.contains('الرحيم')) {
        return tokens.sublist(count).join(' ').trim();
      }
    }
    return raw;
  }
}
