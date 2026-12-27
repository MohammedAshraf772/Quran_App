import 'package:quran_app/features/quran/data/models/ayah_model.dart';

class BasmalaHelper {
  static const String defaultBasmala = 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ';
  static final RegExp _marks = RegExp(
    r'[\u0610-\u061A\u064B-\u065F\u0670\u06D6-\u06ED\u0640]',
  );
  static bool shouldShowBar({
    required int surahNumber,
    required int pageNumber,
  }) {
    return surahNumber != 9 && pageNumber == 1;
  }

  static String _plain(String text) {
    return text
        .replaceAll(_marks, '')
        .replaceAll(RegExp(r'[ٱأإآ]'), 'ا')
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
    final plain = _plain(raw);
    const target = 'بسم الله الرحمن الرحيم';
    if (!plain.startsWith(target)) return raw;

    final words = raw.split(RegExp(r'\s+'));
    if (words.length <= 4) return raw;
    return words.sublist(4).join(' ').trim();
  }
}
