import '../../data/models/ayah_model.dart';

class BasmalaHelper {
  static const String defaultBasmala = 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ';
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

  static String ayahTextForDisplay({
    required AyahModel ayah,
    required int surahNumber,
    required int indexInPage,
  }) {
    return ayah.text.trim();
  }
}
