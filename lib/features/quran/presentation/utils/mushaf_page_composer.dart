import '../../data/models/ayah_model.dart';
import '../../data/models/surah_model.dart';
import '../model/mushaf_page_block.dart';

class MushafPageComposer {
  static bool shouldMergeShortSurahs(int surahNumber) {
    return surahNumber >= 93;
  }

  static List<MushafPageBlock> composeBlocksForSurah({
    required SurahModel currentSurah,
    required List<SurahModel> allSurahs,
    required List<AyahModel> currentPageAyahs,
    required Map<int, List<AyahModel>>? ayahsBySurah,
    int maxAyahsPerComposedPage = 16,
  }) {
    final primaryBlock = MushafPageBlock(
      surahNumber: currentSurah.number,
      surahName: currentSurah.name,
      ayahs: currentPageAyahs,
      isSurahStart:
          currentPageAyahs.isNotEmpty &&
          currentPageAyahs.first.numberInSurah == 1,
    );
    if (!shouldMergeShortSurahs(currentSurah.number) ||
        ayahsBySurah == null ||
        allSurahs.isEmpty) {
      return [primaryBlock];
    }
    final blocks = <MushafPageBlock>[primaryBlock];
    var totalAyahs = currentPageAyahs.length;
    final currentIndex = allSurahs.indexWhere(
      (s) => s.number == currentSurah.number,
    );
    if (currentIndex < 0) return blocks;
    for (var i = currentIndex + 1; i < allSurahs.length; i++) {
      final nextSurah = allSurahs[i];
      if (!shouldMergeShortSurahs(nextSurah.number)) break;
      final nextAyahs = ayahsBySurah[nextSurah.number] ?? const <AyahModel>[];
      if (nextAyahs.isEmpty) continue;
      if (totalAyahs + nextAyahs.length > maxAyahsPerComposedPage &&
          blocks.isNotEmpty) {
        break;
      }
      blocks.add(
        MushafPageBlock(
          surahNumber: nextSurah.number,
          surahName: nextSurah.name,
          ayahs: nextAyahs,
          isSurahStart: nextAyahs.first.numberInSurah == 1,
        ),
      );
      totalAyahs += nextAyahs.length;
    }
    return blocks;
  }
}
