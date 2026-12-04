import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../quran/data/models/surah_model.dart';
import '../../../quran/presentation/cubit/quran_cubit.dart';
import '../../../quran/presentation/cubit/quran_state.dart';
import 'surah_title.dart';

class HomeSurahList extends StatelessWidget {
  final String query;
  final VoidCallback onReturnFromDetails;

  const HomeSurahList({
    super.key,
    required this.query,
    required this.onReturnFromDetails,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<QuranCubit, QuranState>(
      builder: (context, state) {
        if (state is QuranLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state is QuranError) {
          return Center(child: Text(state.message));
        }
        if (state is QuranLoaded) {
          final normalizedQuery = _normalizeArabic(query.trim());
          final surahs =
              normalizedQuery.isEmpty
                  ? state.surahs
                  : state.surahs.where((surah) {
                    return _normalizeArabic(
                          surah.name,
                        ).contains(normalizedQuery) ||
                        _normalizeArabic(
                          surah.englishName,
                        ).contains(normalizedQuery) ||
                        _normalizeArabic(
                          surah.englishNameTranslation,
                        ).contains(normalizedQuery) ||
                        surah.number.toString().contains(normalizedQuery);
                  }).toList();

          if (surahs.isEmpty) {
            return Center(
              child: Text(
                'no_results'.tr(),
                style: TextStyle(
                  fontSize: 18.sp,
                  color: Theme.of(context).textTheme.bodyLarge?.color,
                ),
              ),
            );
          }

          return ListView.separated(
            padding: EdgeInsets.only(bottom: 20.h),
            itemCount: surahs.length,
            separatorBuilder: (_, __) => SizedBox(height: 16.h),
            itemBuilder: (context, index) {
              final SurahModel surah = surahs[index];
              return SurahTile(
                surah: surah,
                allSurahs: state.surahs,
                onReturn: onReturnFromDetails,
              );
            },
          );
        }
        return const SizedBox.shrink();
      },
    );
  }

  String _normalizeArabic(String text) {
    return text
        .toLowerCase()
        .replaceAll(RegExp(r'[أإآا]'), 'ا')
        .replaceAll('ة', 'ه')
        .replaceAll('ى', 'ي')
        .replaceAll(RegExp(r'[\u064B-\u065F\u0670\u0640]'), '');
  }
}
