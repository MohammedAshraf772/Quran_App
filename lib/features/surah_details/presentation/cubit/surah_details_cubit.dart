import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/services/local_storage_service.dart';
import '../../../quran/data/models/ayah_model.dart';
import '../../../quran/data/models/surah_model.dart';
import '../../../quran/data/repositories/quran_repository.dart';
import '../../../quran/presentation/model/mushaf_page_block.dart';
import 'surah_details_state.dart';

class SurahDetailsCubit extends Cubit<SurahDetailsState> {
  final QuranRepository _repository;

  SurahDetailsCubit(this._repository) : super(const SurahDetailsState());

  Future<void> loadSurah(SurahModel surah) async {
    emit(state.copyWith(isLoading: true, errorMessage: null));

    try {
      final ayahs = await _repository.getSurahDetails(surah.number);
      if (ayahs.isEmpty) {
        emit(
          state.copyWith(
            isLoading: false,
            ayahs: const [],
            pages: const [],
            pageNumbers: const [],
            pageBlocks: const {},
          ),
        );
        return;
      }

      await LocalStorageService.saveLastRead(
        surahNumber: surah.number,
        surahName: surah.englishName,
        ayahNumber: ayahs.first.number,
        pageNumber: ayahs.first.page,
        ayahText: ayahs.first.text,
      );

      final grouped = <int, List<AyahModel>>{};
      for (final ayah in ayahs) {
        grouped.putIfAbsent(ayah.page, () => []).add(ayah);
      }

      final sortedPages = grouped.keys.toList()..sort();
      final pages = sortedPages.map((p) => grouped[p]!).toList();

      final pageBlocks = await _buildBlocksForShortSurahs(
        surah: surah,
        sortedPages: sortedPages,
        pages: pages,
        totalAyahsCount: ayahs.length,
      );

      var initialIndex = 0;
      final lastRead = LocalStorageService.getLastRead();
      if (lastRead['surahNumber'] == surah.number) {
        final savedIndex = sortedPages.indexOf(lastRead['pageNumber']);
        if (savedIndex != -1) {
          initialIndex = savedIndex;
        }
      }

      if (!isClosed) {
        emit(
          state.copyWith(
            isLoading: false,
            ayahs: ayahs,
            pages: pages,
            pageNumbers: sortedPages,
            currentPageIndex: initialIndex,
            pageBlocks: pageBlocks,
          ),
        );
      }
    } catch (e) {
      if (!isClosed) {
        emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
      }
    }
  }

  Future _buildBlocksForShortSurahs({
    required SurahModel surah,
    required List<int> sortedPages,
    required List<List<AyahModel>> pages,
    required int totalAyahsCount,
  }) async {
    final blocksByIndex = <int, List<MushafPageBlock>>{};

    for (var i = 0; i < pages.length; i++) {
      final pageAyahs = pages[i];
      blocksByIndex[i] = [
        MushafPageBlock(
          surahNumber: surah.number,
          surahName: surah.name,
          ayahs: pageAyahs,
          isSurahStart:
              pageAyahs.isNotEmpty && pageAyahs.first.numberInSurah == 1,
        ),
      ];
    }

    // دمج السور القصيرة المتتالية (مثل الإخلاص والفلق والناس) في نفس الصفحة
    if (surah.number >= 93 && totalAyahsCount <= 15 && pages.isNotEmpty) {
      final combined = <MushafPageBlock>[...blocksByIndex[0]!];
      var count = totalAyahsCount;

      for (var nextNum = surah.number + 1; nextNum <= 114; nextNum++) {
        if (nextNum == 9) break;
        try {
          final nextAyahs = await _repository.getSurahDetails(nextNum);
          if (nextAyahs.isEmpty) break;
          if (count + nextAyahs.length > 18) break;

          combined.add(
            MushafPageBlock(
              surahNumber: nextNum,
              surahName: _arabicSurahName(nextNum),
              ayahs: nextAyahs,
              isSurahStart: nextAyahs.first.numberInSurah == 1,
            ),
          );
          count += nextAyahs.length;
        } catch (_) {
          break;
        }
      }

      if (combined.length > 1) {
        blocksByIndex[0] = combined;
      }
    }

    return blocksByIndex;
  }

  String _arabicSurahName(int number) {
    const names = <int, String>{112: 'الإخلاص', 113: 'الفلق', 114: 'الناس'};
    return names[number] ?? 'سورة $number';
  }

  Future<void> onPageChanged(SurahModel surah, int index) async {
    if (index < 0 || index >= state.pages.length) return;

    final firstAyah = state.pages[index].first;
    await LocalStorageService.saveLastRead(
      surahNumber: surah.number,
      surahName: surah.englishName,
      ayahNumber: firstAyah.number,
      pageNumber: firstAyah.page,
      ayahText: firstAyah.text,
    );

    if (!isClosed) {
      emit(state.copyWith(currentPageIndex: index));
    }
  }
}
