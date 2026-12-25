import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/network/api_service.dart';
import '../../../../core/services/audio_service.dart';
import '../../../../core/services/local_storage_service.dart';
import '../../../bookmark/bookmark_model.dart';
import '../../../quran/data/datasource/quran_remote_datasource.dart';
import '../../../quran/data/models/ayah_model.dart';
import '../../../quran/data/models/surah_model.dart';
import '../../../quran/data/repositories/quran_repository.dart';
import '../../../quran/presentation/widgets/mushaf_page_frame.dart';
import '../cubit/audio_cubit.dart';
import '../cubit/audio_state.dart';
import '../cubit/surah_details_cubit.dart';
import '../cubit/surah_details_state.dart';
import '../widgets/audio_player_bar.dart';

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
  bool _hasJumpedToSavedPage = false;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _goToNextSurah() async {
    final idx = widget.allSurahs.indexWhere(
      (s) => s.number == widget.surah.number,
    );
    if (idx == -1 || idx >= widget.allSurahs.length - 1) return;

    final nextSurah = widget.allSurahs[idx + 1];
    await LocalStorageService.saveLastRead(
      surahName: nextSurah.englishName,
      ayahNumber: 1,
      pageNumber: 1,
      surahNumber: nextSurah.number,
      ayahText: '',
    );

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder:
            (_) => SurahDetailsScreen(
              surah: nextSurah,
              allSurahs: widget.allSurahs,
              autoNextSurah: true,
            ),
      ),
    );
  }

  Future<void> _addBookmark(BuildContext context) async {
    await LocalStorageService.addBookmark(
      BookmarkModel(
        surahNumber: widget.surah.number,
        surahName: widget.surah.name,
        englishName: widget.surah.englishName,
      ),
    );
    if (!context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Added to bookmarks')));
  }

  void _shareSurah(List<AyahModel> ayahs) {
    final text = ayahs.map((e) => e.text).join(' ');
    Share.share('${widget.surah.name}\n\n$text');
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AudioCubit, AudioState>(
      listenWhen: (prev, curr) => curr.isCompleted && !prev.isCompleted,
      listener: (context, _) async {
        if (widget.autoNextSurah) {
          await _goToNextSurah();
        }
      },
      child: BlocConsumer<SurahDetailsCubit, SurahDetailsState>(
        listener: (context, state) {
          if (!state.isLoading &&
              !_hasJumpedToSavedPage &&
              state.pages.isNotEmpty) {
            _hasJumpedToSavedPage = true;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (_pageController.hasClients) {
                _pageController.jumpToPage(state.currentPageIndex);
              }
            });
          }
        },
        builder: (context, detailsState) {
          final isDark = Theme.of(context).brightness == Brightness.dark;
          final bgColor =
              isDark ? const Color(0xFF141816) : const Color(0xFFFAF6EC);

          return Scaffold(
            backgroundColor: bgColor,
            bottomNavigationBar: AudioPlayerBar(
              surahNumber: widget.surah.number,
              onBookmarkPressed: () => _addBookmark(context),
              onSharePressed: () => _shareSurah(detailsState.ayahs),
            ),
            body:
                detailsState.isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : SafeArea(
                      child: Column(
                        children: [
                          Expanded(child: _buildPages(context, detailsState)),
                          _buildPageFooter(context, detailsState),
                        ],
                      ),
                    ),
          );
        },
      ),
    );
  }

  Widget _buildPages(BuildContext context, SurahDetailsState state) {
    final startOffsets = <int>[];
    var runningOffset = 0;
    for (final page in state.pages) {
      startOffsets.add(runningOffset);
      runningOffset += page.length;
    }

    return BlocBuilder<AudioCubit, AudioState>(
      builder: (context, audioState) {
        return PageView.builder(
          controller: _pageController,
          itemCount: state.pages.isEmpty ? 0 : state.pages.length + 1,
          onPageChanged: (index) async {
            if (index < state.pages.length) {
              await context.read<SurahDetailsCubit>().onPageChanged(
                widget.surah,
                index,
              );
            } else if (widget.autoNextSurah) {
              await _goToNextSurah();
            }
          },
          itemBuilder: (context, index) {
            if (index == state.pages.length) {
              return const Center(child: CircularProgressIndicator());
            }

            final pageNum =
                index < state.pageNumbers.length
                    ? state.pageNumbers[index]
                    : (index + 1);

            return MushafPageFrame(
              key: ValueKey('surah_${widget.surah.number}_page_$pageNum'),
              surahName: widget.surah.name,
              surahNumber: widget.surah.number,
              pageNumber: pageNum,
              ayahs: state.pages[index],
              currentAyahIndex: audioState.currentAyahIndex,
              globalStartIndex:
                  index < startOffsets.length ? startOffsets[index] : 0,
              onBackPressed: () async {
                await context.read<AudioCubit>().stop();
                if (!context.mounted) return;
                Navigator.pop(context);
              },
            );
          },
        );
      },
    );
  }

  Widget _buildPageFooter(BuildContext context, SurahDetailsState state) {
    final safeIndex =
        state.pageNumbers.isEmpty
            ? 0
            : state.currentPageIndex.clamp(0, state.pageNumbers.length - 1);
    final pageNum =
        state.pageNumbers.isEmpty ? 1 : state.pageNumbers[safeIndex];

    return Container(
      margin: EdgeInsets.only(bottom: 8.h, top: 2.h),
      child: Text(
        '${'page'.tr()} $pageNum',
        style: TextStyle(
          fontSize: 16.sp,
          fontWeight: FontWeight.bold,
          color: Theme.of(context).textTheme.bodyLarge?.color,
        ),
      ),
    );
  }
}
