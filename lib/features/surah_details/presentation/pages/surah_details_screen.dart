import 'package:flutter/material.dart';

import '../../../quran/data/models/surah_model.dart';
import '../controllers/surah_details_actions.dart';
import '../controllers/surah_navigator.dart';
import '../widgets/audio_player_bar.dart';
import '../widgets/surah_details_listeners.dart';
import '../widgets/surah_details_providers.dart';
import '../widgets/surah_page_footer.dart';
import '../widgets/surah_pages_view.dart';

class SurahDetailsScreen extends StatelessWidget {
  final SurahModel surah;
  final List<SurahModel> allSurahs;
  final bool autoNextSurah;

  const SurahDetailsScreen({
    super.key,
    required this.surah,
    required this.allSurahs,
    this.autoNextSurah = true,
  });

  @override
  Widget build(BuildContext context) {
    final actions = SurahDetailsActions(surah: surah, allSurahs: allSurahs);

    return SurahDetailsProviders(
      surah: surah,
      child: SurahDetailsListeners(
        surah: surah,
        allSurahs: allSurahs,
        autoNext: autoNextSurah,
        builder: (ctx, state, controller) {
          final dark = Theme.of(ctx).brightness == Brightness.dark;
          final page =
              state.pageNumbers.isEmpty
                  ? 1
                  : state.pageNumbers[state.currentPageIndex.clamp(
                    0,
                    state.pageNumbers.length - 1,
                  )];

          return Scaffold(
            backgroundColor:
                dark ? const Color(0xFF141816) : const Color(0xFFFAF6EC),
            bottomNavigationBar: AudioPlayerBar(
              surahNumber: surah.number,
              onBookmarkPressed: () => actions.addBookmark(ctx),
              onSharePressed: () => actions.shareSurah(state.ayahs),
            ),
            body:
                state.isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : SafeArea(
                      child: Column(
                        children: [
                          Expanded(
                            child: SurahPagesView(
                              surah: surah,
                              state: state,
                              controller: controller,
                              onReachedEnd:
                                  () => SurahNavigator.goToNext(
                                    context: ctx,
                                    currentSurah: surah,
                                    allSurahs: allSurahs,
                                    autoNext: autoNextSurah,
                                  ),
                              onReachedStart:
                                  () => SurahNavigator.goToPrevious(
                                    context: ctx,
                                    currentSurah: surah,
                                    allSurahs: allSurahs,
                                  ),
                            ),
                          ),
                          SurahPageFooter(pageNumber: page),
                        ],
                      ),
                    ),
          );
        },
      ),
    );
  }
}
