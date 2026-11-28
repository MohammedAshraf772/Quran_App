import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/services/local_storage_service.dart';
import '../../../quran/data/models/ayah_model.dart';
import '../../../quran/data/models/surah_model.dart';
import '../../../quran/data/repositories/quran_repository.dart';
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
          ),
        );
      }
    } catch (e) {
      if (!isClosed) {
        emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
      }
    }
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
