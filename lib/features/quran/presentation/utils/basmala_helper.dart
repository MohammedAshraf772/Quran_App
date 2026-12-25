import '../../data/models/ayah_model.dart';

class BasmalaHelper {
  static const String defaultBasmala = 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ';

  static const List<String> _variants = [
    'بسم الله الرحمن الرحيم',
    'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
    'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ',
  ];

  static bool shouldShowBar({
    required int surahNumber,
    required int pageNumber,
  }) {
    return surahNumber != 9 && pageNumber == 1;
  }

  static String cleanAyahText({
    required AyahModel ayah,
    required int surahNumber,
    required bool isFirstInList,
  }) {
    final trimmed = ayah.text.trim();
    if (!isFirstInList || surahNumber == 1) return trimmed;

    for (final variant in _variants) {
      if (trimmed.startsWith(variant)) {
        return trimmed.substring(variant.length).trim();
      }
    }
    return trimmed;
  }
}
