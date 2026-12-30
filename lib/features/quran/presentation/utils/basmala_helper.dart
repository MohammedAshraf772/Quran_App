import '../../data/models/ayah_model.dart';

class BasmalaHelper {
  static const String defaultBasmala = 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ';

  static final RegExp _marksAndSpaces = RegExp(
    r'[\u0610-\u061A\u064B-\u065F\u0670\u06D6-\u06ED\u0640\u200C-\u200F\u0600-\u0605\u06DD\u06DE\u06E9\u06E4]',
  );

  static bool shouldShowBar({
    required int surahNumber,
    required int pageNumber,
    required List<AyahModel> ayahs,
  }) {
    if (surahNumber == 9) return false;
    if (surahNumber == 1) return pageNumber == 1;
    final isFirstAyah = ayahs.isNotEmpty && ayahs.first.numberInSurah == 1;
    return pageNumber == 1 || pageNumber == 2 || isFirstAyah;
  }

  static bool shouldSkipAyah({
    required AyahModel ayah,
    required int surahNumber,
    required int indexInPage,
  }) {
    return surahNumber == 1 && indexInPage == 0 && ayah.numberInSurah == 1;
  }

  static String _normalizeArabic(String input) {
    return input
        .replaceAll(_marksAndSpaces, '')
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
    if (raw.isEmpty) return raw;
    if (surahNumber == 1 || surahNumber == 9) return raw;
    if (indexInPage != 0 || ayah.numberInSurah != 1) return raw;

    final rawTokens = raw.split(RegExp(r'\s+'));
    if (rawTokens.length <= 4) return raw;

    final normalizedTokens = rawTokens.map(_normalizeArabic).toList();
    const basmalaParts = ['بسم', 'الله', 'الرحمن', 'الرحيم'];

    var matched = 0;
    var i = 0;
    while (i < normalizedTokens.length && matched < basmalaParts.length) {
      final token = normalizedTokens[i];
      if (token.isEmpty) {
        i++;
        continue;
      }
      if (token == basmalaParts[matched] ||
          token.startsWith(basmalaParts[matched])) {
        matched++;
        i++;
      } else {
        break;
      }
    }

    if (matched == basmalaParts.length && i < rawTokens.length) {
      return rawTokens.sublist(i).join(' ').trim();
    }

    return raw;
  }
}
