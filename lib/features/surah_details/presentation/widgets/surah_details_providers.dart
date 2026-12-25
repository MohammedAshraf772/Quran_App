import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/api_service.dart';
import '../../../../core/services/audio_service.dart';
import '../../../quran/data/datasource/quran_remote_datasource.dart';
import '../../../quran/data/models/surah_model.dart';
import '../../../quran/data/repositories/quran_repository.dart';
import '../cubit/audio_cubit.dart';
import '../cubit/surah_details_cubit.dart';

class SurahDetailsProviders extends StatelessWidget {
  final SurahModel surah;
  final Widget child;

  const SurahDetailsProviders({
    super.key,
    required this.surah,
    required this.child,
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
      child: child,
    );
  }
}
