import '../../data/models/ayah_model.dart';

class BasmalaHelper {
  static const String defaultBasmala = 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ';
  static final RegExp _marks = RegExp(
    r'[\u0610-\u061A\u064B-\u065F\u0670\u06D6-\u06ED\u0640\u200C-\u200F]',
  );
  static bool shouldShowBar({
    required int surahNumber,
    required int pageNumber,
  }) {
    return surahNumber != 9 && pageNumber == 1;
  }

  static String _normalize(String text) {
    return text
        .replaceAll(_marks, '')
        .replaceAll(RegExp(r'[ٱأإآء]'), 'ا')
        .replaceAll('ى', 'ي')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  static String cleanAyahText({
    required AyahModel ayah,
    required int surahNumber,
    required bool isFirstInList,
  }) {
    final raw = ayah.text.trim();
    if (!isFirstInList || surahNumber == 1 || raw.isEmpty) return raw;
    final words = raw.split(RegExp(r'\s+'));
    if (words.length <= 4) return raw;
    final firstFour = _normalize(words.take(4).join(' '));
    final looksLikeBasmala =
        firstFour.contains('بسم') &&
        firstFour.contains('الله') &&
        firstFour.contains('الرحمن') &&
        firstFour.contains('الرحيم');

    if (!looksLikeBasmala) return raw;
    return words.sublist(4).join(' ').trim();
  }
}
