import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../core/services/local_storage_service.dart';
import '../../../bookmark/bookmark_model.dart';
import '../../../quran/data/models/ayah_model.dart';
import '../../../quran/data/models/surah_model.dart';

class SurahDetailsActions {
  final SurahModel surah;
  final List<SurahModel> allSurahs;
  const SurahDetailsActions({required this.surah, required this.allSurahs});
  SurahModel? nextSurah() {
    final idx = allSurahs.indexWhere((s) => s.number == surah.number);
    if (idx == -1 || idx >= allSurahs.length - 1) return null;
    return allSurahs[idx + 1];
  }

  Future<void> saveNextLastRead(SurahModel next) async {
    await LocalStorageService.saveLastRead(
      surahName: next.englishName,
      ayahNumber: 1,
      pageNumber: 1,
      surahNumber: next.number,
      ayahText: '',
    );
  }

  Future<void> addBookmark(BuildContext context) async {
    await LocalStorageService.addBookmark(
      BookmarkModel(
        surahNumber: surah.number,
        surahName: surah.name,
        englishName: surah.englishName,
      ),
    );
    if (!context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Added to bookmarks')));
  }

  void shareSurah(List<AyahModel> ayahs) {
    final text = ayahs.map((e) => e.text).join(' ');
    Share.share('${surah.name}\n\n$text');
  }
}
