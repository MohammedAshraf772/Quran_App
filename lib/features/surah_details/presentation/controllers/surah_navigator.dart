import 'package:flutter/material.dart';

import '../../../../core/services/local_storage_service.dart';
import '../../../quran/data/models/surah_model.dart';
import '../pages/surah_details_screen.dart';
import 'surah_details_actions.dart';

class SurahNavigator {
  static Future<void> goToNext({
    required BuildContext context,
    required SurahModel currentSurah,
    required List<SurahModel> allSurahs,
    required bool autoNext,
  }) async {
    if (!autoNext) return;
    final actions = SurahDetailsActions(
      surah: currentSurah,
      allSurahs: allSurahs,
    );
    final next = actions.nextSurah();
    if (next == null) return;

    await _openSurah(context: context, target: next, allSurahs: allSurahs);
  }

  static Future<void> goToPrevious({
    required BuildContext context,
    required SurahModel currentSurah,
    required List<SurahModel> allSurahs,
  }) async {
    final idx = allSurahs.indexWhere((s) => s.number == currentSurah.number);
    if (idx <= 0) return;

    final previous = allSurahs[idx - 1];
    await _openSurah(context: context, target: previous, allSurahs: allSurahs);
  }

  static Future<void> _openSurah({
    required BuildContext context,
    required SurahModel target,
    required List<SurahModel> allSurahs,
  }) async {
    await LocalStorageService.saveLastRead(
      surahName: target.englishName,
      ayahNumber: 1,
      pageNumber: 1,
      surahNumber: target.number,
      ayahText: '',
    );

    if (!context.mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => SurahDetailsScreen(surah: target, allSurahs: allSurahs),
      ),
    );
  }
}
