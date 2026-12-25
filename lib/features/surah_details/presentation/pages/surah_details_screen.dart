import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/network/api_service.dart';
import '../../../../core/services/audio_service.dart';
import '../../../quran/data/datasource/quran_remote_datasource.dart';
import '../../../quran/data/models/surah_model.dart';
import '../../../quran/data/repositories/quran_repository.dart';
import '../../../quran/presentation/widgets/mushaf_page_frame.dart';
import '../controllers/surah_details_actions.dart';
import '../cubit/audio_cubit.dart';
import '../cubit/audio_state.dart';
import '../cubit/surah_details_cubit.dart';
import '../cubit/surah_details_state.dart';
import '../widgets/audio_player_bar.dart';
import '../widgets/surah_page_footer.dart';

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
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create:
              (_) => SurahDetailsCubit(
                QuranRepository(QuranRemoteDataSource(ApiService())),
              )..loadSurah(surah),
        ),
        BlocProvider(create: (_) => AudioCubit(audioService: AudioService())),
      ],
      child: _SurahDetailsView(
        surah: surah,
        allSurahs: allSurahs,
        autoNextSurah: autoNextSurah,
      ),
    );
  }
}

class _SurahDetailsView extends StatefulWidget {
  final SurahModel surah;
  final List<SurahModel> allSurahs;
  final bool autoNextSurah;
  const _SurahDetailsView({
    required this.surah,
    required this.allSurahs,
    required this.autoNextSurah,
  });
  @override
  State<_SurahDetailsView> createState() => _SurahDetailsViewState();
}

class _SurahDetailsViewState extends State<_SurahDetailsView> {
  final PageController _pageController = PageController();
  bool _jumped = false;
  SurahDetailsActions get _actions =>
      SurahDetailsActions(surah: widget.surah, allSurahs: widget.allSurahs);
  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _goNext() async {
    final next = _actions.nextSurah();
    if (next == null) return;
    await _actions.saveNextLastRead(next);
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder:
            (_) => SurahDetailsScreen(
              surah: next,
              allSurahs: widget.allSurahs,
              autoNextSurah: true,
            ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AudioCubit, AudioState>(
      listenWhen: (p, c) => c.isCompleted && !p.isCompleted,
      listener: (_, _) async {
        if (widget.autoNextSurah) await _goNext();
      },
      child: BlocConsumer<SurahDetailsCubit, SurahDetailsState>(
        listener: (_, state) {
          if (!state.isLoading && !_jumped && state.pages.isNotEmpty) {
            _jumped = true;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (_pageController.hasClients) {
                _pageController.jumpToPage(state.currentPageIndex);
              }
            });
          }
        },
        builder: (context, state) {
          final isDark = Theme.of(context).brightness == Brightness.dark;
          final bg = isDark ? const Color(0xFF141816) : const Color(0xFFFAF6EC);
          final pageNum =
              state.pageNumbers.isEmpty
                  ? 1
                  : state.pageNumbers[state.currentPageIndex.clamp(
                    0,
                    state.pageNumbers.length - 1,
                  )];
          return Scaffold(
            backgroundColor: bg,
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
                          Expanded(child: _pages(context, state)),
                          SurahPageFooter(pageNumber: pageNum),
                        ],
                      ),
                    ),
          );
        },
      ),
    );
  }

  Widget _pages(BuildContext context, SurahDetailsState state) {
    final offsets = <int>[];
    var sum = 0;
    for (final p in state.pages) {
      offsets.add(sum);
      sum += p.length;
    }
    return BlocBuilder<AudioCubit, AudioState>(
      builder:
          (context, audio) => PageView.builder(
            controller: _pageController,
            itemCount: state.pages.isEmpty ? 0 : state.pages.length + 1,
            onPageChanged: (i) async {
              if (i < state.pages.length) {
                await context.read<SurahDetailsCubit>().onPageChanged(
                  widget.surah,
                  i,
                );
              } else if (widget.autoNextSurah) {
                await _goNext();
              }
            },
            itemBuilder: (context, i) {
              if (i == state.pages.length) {
                return const Center(child: CircularProgressIndicator());
              }
              final pNum =
                  i < state.pageNumbers.length ? state.pageNumbers[i] : (i + 1);
              return MushafPageFrame(
                key: ValueKey('surah_${widget.surah.number}_page_$pNum'),
                surahName: widget.surah.name,
                surahNumber: widget.surah.number,
                pageNumber: pNum,
                ayahs: state.pages[i],
                currentAyahIndex: audio.currentAyahIndex,
                globalStartIndex: i < offsets.length ? offsets[i] : 0,
                onBackPressed: () async {
                  await context.read<AudioCubit>().stop();
                  if (!context.mounted) return;
                  Navigator.pop(context);
                },
              );
            },
          ),
    );
  }
}
