import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/services/local_storage_service.dart';
import '../../../quran/data/models/surah_model.dart';
import '../controllers/surah_details_actions.dart';
import '../cubit/audio_cubit.dart';
import '../cubit/audio_state.dart';
import '../cubit/surah_details_cubit.dart';
import '../cubit/surah_details_state.dart';
import '../widgets/audio_player_bar.dart';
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
    return SurahDetailsProviders(
      surah: surah,
      child: _Body(surah: surah, allSurahs: allSurahs, autoNext: autoNextSurah),
    );
  }
}

class _Body extends StatefulWidget {
  final SurahModel surah;
  final List<SurahModel> allSurahs;
  final bool autoNext;

  const _Body({
    required this.surah,
    required this.allSurahs,
    required this.autoNext,
  });

  @override
  State<_Body> createState() => _BodyState();
}

class _BodyState extends State<_Body> {
  final _controller = PageController();
  bool _jumped = false;

  SurahDetailsActions get _actions =>
      SurahDetailsActions(surah: widget.surah, allSurahs: widget.allSurahs);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _goNext() async {
    final next = _actions.nextSurah();
    if (next == null) return;
    await LocalStorageService.saveLastRead(
      surahName: next.englishName,
      ayahNumber: 1,
      pageNumber: 1,
      surahNumber: next.number,
      ayahText: '',
    );
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder:
            (_) => SurahDetailsScreen(surah: next, allSurahs: widget.allSurahs),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AudioCubit, AudioState>(
      listenWhen: (p, c) => c.isCompleted && !p.isCompleted,
      listener: (_, _) async {
        if (widget.autoNext) await _goNext();
      },
      child: BlocConsumer<SurahDetailsCubit, SurahDetailsState>(
        listener: (_, state) {
          if (!state.isLoading && !_jumped && state.pages.isNotEmpty) {
            _jumped = true;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (_controller.hasClients)
                _controller.jumpToPage(state.currentPageIndex);
            });
          }
        },
        builder: (context, state) {
          final dark = Theme.of(context).brightness == Brightness.dark;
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
              surahNumber: widget.surah.number,
              onBookmarkPressed: () => _actions.addBookmark(context),
              onSharePressed: () => _actions.shareSurah(state.ayahs),
            ),
            body:
                state.isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : SafeArea(
                      child: Column(
                        children: [
                          Expanded(
                            child: SurahPagesView(
                              surah: widget.surah,
                              state: state,
                              controller: _controller,
                              onReachedEnd: () {
                                if (widget.autoNext) _goNext();
                              },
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
