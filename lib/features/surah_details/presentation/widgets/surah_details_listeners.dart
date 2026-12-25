import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quran_app/features/surah_details/presentation/controllers/surah_navigator.dart';
import '../../../quran/data/models/surah_model.dart';
import '../cubit/audio_cubit.dart';
import '../cubit/audio_state.dart';
import '../cubit/surah_details_cubit.dart';
import '../cubit/surah_details_state.dart';

class SurahDetailsListeners extends StatefulWidget {
  final SurahModel surah;
  final List<SurahModel> allSurahs;
  final bool autoNext;
  final Widget Function(
    BuildContext context,
    SurahDetailsState state,
    PageController controller,
  )
  builder;
  const SurahDetailsListeners({
    super.key,
    required this.surah,
    required this.allSurahs,
    required this.autoNext,
    required this.builder,
  });

  @override
  State<SurahDetailsListeners> createState() => _SurahDetailsListenersState();
}

class _SurahDetailsListenersState extends State<SurahDetailsListeners> {
  final _controller = PageController();
  bool _jumped = false;
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AudioCubit, AudioState>(
      listenWhen: (p, c) => c.isCompleted && !p.isCompleted,
      listener:
          (ctx, _) => SurahNavigator.goToNext(
            context: ctx,
            currentSurah: widget.surah,
            allSurahs: widget.allSurahs,
            autoNext: widget.autoNext,
          ),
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
        builder: (ctx, state) => widget.builder(ctx, state, _controller),
      ),
    );
  }
}
