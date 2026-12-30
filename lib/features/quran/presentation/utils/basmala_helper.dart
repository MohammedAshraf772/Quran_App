import '../../data/models/ayah_model.dart';

class BasmalaHelper {
  static const String defaultBasmala = 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ';

  static final RegExp _diacritics = RegExp(
    r'[\u0610-\u061A\u064B-\u065F\u0670\u06D6-\u06ED\u0640\u200C-\u200F\u0600-\u0605\u06DD\u06DE\u06E9\u06E4]',
  );

  static bool shouldShowBar({
    required int surahNumber,
    required int pageNumber,
    required List<AyahModel> ayahs,
  }) {
    if (surahNumber == 9) return false;
    if (surahNumber == 1) return pageNumber == 1;
    final startsAtFirstAyah =
        ayahs.isNotEmpty && ayahs.first.numberInSurah == 1;
    return startsAtFirstAyah || pageNumber == 1 || pageNumber == 2;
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
        .replaceAll(_diacritics, '')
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

    final tokens = raw.split(RegExp(r'\s+'));
    if (tokens.length <= 4) return raw;

    final firstFourSimple = _simplify(tokens.take(4).join(' '));
    final hasBism = firstFourSimple.contains('بسم');
    final hasAllah = firstFourSimple.contains('الله');
    final hasRahman = firstFourSimple.contains('الرحمن');
    final hasRahim = firstFourSimple.contains('الرحيم');

    if (hasBism && hasAllah && hasRahman && hasRahim) {
      return tokens.sublist(4).join(' ').trim();
    }

    // في حال كانت البسملة مدموجة في أول 5 كلمات بسبب علامات وقف أو مسافات إضافية
    if (tokens.length > 5) {
      final firstFiveSimple = _simplify(tokens.take(5).join(' '));
      if (firstFiveSimple.contains('بسم') &&
          firstFiveSimple.contains('الله') &&
          firstFiveSimple.contains('الرحمن') &&
          firstFiveSimple.contains('الرحيم')) {
        return tokens.sublist(5).join(' ').trim();
      }
    }

    return raw;
  }
}
