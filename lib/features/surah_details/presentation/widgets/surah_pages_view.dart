import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../quran/data/models/surah_model.dart';
import '../../../quran/presentation/widgets/mushaf_page_frame.dart';
import '../cubit/audio_cubit.dart';
import '../cubit/audio_state.dart';
import '../cubit/surah_details_cubit.dart';
import '../cubit/surah_details_state.dart';

class SurahPagesView extends StatelessWidget {
  final SurahModel surah;
  final SurahDetailsState state;
  final PageController controller;
  final VoidCallback onReachedEnd;
  final VoidCallback? onReachedStart;
  const SurahPagesView({
    super.key,
    required this.surah,
    required this.state,
    required this.controller,
    required this.onReachedEnd,
    this.onReachedStart,
  });
  List<int> _offsets() {
    final result = <int>[];
    var sum = 0;
    for (final page in state.pages) {
      result.add(sum);
      sum += page.length;
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final offsets = _offsets();
    return BlocBuilder<AudioCubit, AudioState>(
      builder:
          (context, audio) => NotificationListener<ScrollNotification>(
            onNotification: (notification) {
              if (notification is ScrollEndNotification &&
                  controller.hasClients &&
                  controller.page == 0 &&
                  notification.dragDetails != null &&
                  notification.dragDetails!.primaryVelocity != null &&
                  notification.dragDetails!.primaryVelocity! > 0) {
                onReachedStart?.call();
              }
              return false;
            },
            child: PageView.builder(
              controller: controller,
              itemCount: state.pages.isEmpty ? 0 : state.pages.length + 1,
              onPageChanged: (i) async {
                if (i < state.pages.length) {
                  await context.read<SurahDetailsCubit>().onPageChanged(
                    surah,
                    i,
                  );
                } else {
                  onReachedEnd();
                }
              },
              itemBuilder: (context, i) {
                if (i == state.pages.length) {
                  return const Center(child: CircularProgressIndicator());
                }
                final pNum =
                    i < state.pageNumbers.length ? state.pageNumbers[i] : i + 1;
                final blocks = state.pageBlocks[i];
                return MushafPageFrame(
                  key: ValueKey('surah_${surah.number}_page_$pNum'),
                  surahName: surah.name,
                  surahNumber: surah.number,
                  pageNumber: pNum,
                  ayahs: state.pages[i],
                  blocks: blocks,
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
          ),
    );
  }
}
