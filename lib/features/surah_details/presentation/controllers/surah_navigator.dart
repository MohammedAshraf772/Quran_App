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

    await LocalStorageService.saveLastRead(
      surahName: next.englishName,
      ayahNumber: 1,
      pageNumber: 1,
      surahNumber: next.number,
      ayahText: '',
    );

    if (!context.mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => SurahDetailsScreen(surah: next, allSurahs: allSurahs),
      ),
    );
  }
}
