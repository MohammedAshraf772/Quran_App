import 'package:quran_app/features/quran/data/models/ayah_model.dart';

class BasmalaHelper {
  static const String defaultBasmala = 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ';

  static final RegExp _marks = RegExp(
    r'[\u0610-\u061A\u064B-\u065F\u0670\u06D6-\u06ED\u0640\u200C-\u200F]',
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
    return pageNumber == 1 || pageNumber == 2 || startsAtFirstAyah;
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
    if (!isFirstInList || raw.isEmpty) return raw;

    final normalized = _normalize(raw);
    final hasBasmalaWords =
        normalized.contains('بسم') &&
        normalized.contains('الله') &&
        normalized.contains('الرحمن') &&
        normalized.contains('الرحيم');

    if (!hasBasmalaWords) return raw;

    final words = raw.split(RegExp(r'\s+'));
    if (words.length <= 4) return raw;

    final normWords = normalized.split(RegExp(r'\s+'));
    var cutCount = 0;
    for (var i = 0; i < normWords.length && i < 6; i++) {
      final w = normWords[i];
      if (w.startsWith('بس') ||
          w.startsWith('الل') ||
          w.startsWith('الرحم') ||
          w.startsWith('الرحي')) {
        cutCount = i + 1;
      } else if (cutCount > 0) {
        break;
      }
    }

    if (cutCount == 0 || cutCount >= words.length) return raw;
    return words.sublist(cutCount).join(' ').trim();
  }
}
