import 'package:quran_app/features/quran/data/models/ayah_model.dart';

class BasmalaHelper {
  static const String defaultBasmala = 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ';
  static final RegExp _diacriticsAndMarks = RegExp(
    r'[\u0610-\u061A\u064B-\u065F\u0670\u06D6-\u06ED]',
  );
  static final RegExp _leadingBasmalaRegex = RegExp(
    r'^\s*ب?س?م?\s*الل?ه?\s*ال?رحمن?\s*ال?رحيم?\s*',
  );
  static bool shouldShowBar({
    required int surahNumber,
    required int pageNumber,
  }) {
    return surahNumber != 9 && pageNumber == 1;
  }

  static String _normalizeForMatch(String input) {
    final noMarks = input.replaceAll(_diacriticsAndMarks, '');
    return noMarks
        .replaceAll('ٱ', 'ا')
        .replaceAll('أ', 'ا')
        .replaceAll('إ', 'ا')
        .replaceAll('آ', 'ا')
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
    final normalized = _normalizeForMatch(raw);
    final match = _leadingBasmalaRegex.firstMatch(normalized);
    if (match == null) return raw;
    final wordsToSkip = match.group(0)!.trim().split(RegExp(r'\s+')).length;
    final rawWords = raw.split(RegExp(r'\s+'));
    if (wordsToSkip >= rawWords.length) return raw;
    return rawWords.sublist(wordsToSkip).join(' ').trim();
  }
}
