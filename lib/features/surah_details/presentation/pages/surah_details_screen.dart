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
          return Scaffold(
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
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
                          _buildHeader(context),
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

  Widget _buildHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20.h),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF015248), Color(0xFF0A7B65)],
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                onPressed: () async {
                  await context.read<AudioCubit>().stop();
                  if (!context.mounted) return;
                  Navigator.pop(context);
                },
                icon: const Icon(Icons.arrow_back, color: Colors.white),
              ),
            ],
          ),
          Text(
            widget.surah.name,
            style: TextStyle(
              color: Colors.white,
              fontSize: 30.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            widget.surah.englishName,
            style: TextStyle(color: Colors.white70, fontSize: 18.sp),
          ),
        ],
      ),
    );
  }

  Widget _buildPages(BuildContext context, SurahDetailsState state) {
    final indexMap = <AyahModel, int>{
      for (var i = 0; i < state.ayahs.length; i++) state.ayahs[i]: i,
    };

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

            final pageAyahs = state.pages[index];
            return Padding(
              padding: EdgeInsets.all(16.w),
              child: Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(24),
                ),
                padding: EdgeInsets.all(24.w),
                child: SingleChildScrollView(
                  child: RichText(
                    textAlign: TextAlign.center,
                    text: TextSpan(
                      children:
                          pageAyahs.map((ayah) {
                            final globalIndex = indexMap[ayah] ?? -1;
                            final isCurrent =
                                globalIndex == audioState.currentAyahIndex;
                            return TextSpan(
                              text: '${ayah.text} (${ayah.number}) ',
                              style: TextStyle(
                                fontFamily: 'Amiri',
                                fontSize: 30.sp,
                                height: 2.3,
                                color:
                                    isCurrent
                                        ? Colors.green
                                        : Theme.of(
                                          context,
                                        ).textTheme.bodyLarge?.color,
                                fontWeight:
                                    isCurrent
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                              ),
                            );
                          }).toList(),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildPageFooter(BuildContext context, SurahDetailsState state) {
    final pageNum =
        state.pageNumbers.isEmpty
            ? 1
            : state.pageNumbers[state.currentPageIndex];
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      child: Text(
        '${'page'.tr()} $pageNum',
        style: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.bold,
          color: Theme.of(context).textTheme.bodyLarge?.color,
        ),
      ),
    );
  }
}
