import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/services/local_storage_service.dart';
import '../../../bookmark/bookmark_model.dart';
import '../../../quran/data/models/surah_model.dart';
import '../../../surah_details/presentation/pages/surah_details_screen.dart';

class SurahTile extends StatelessWidget {
  final SurahModel surah;
  final List<SurahModel> allSurahs;
  final VoidCallback onReturn;
  final bool autoNextSurah;

  const SurahTile({
    super.key,
    required this.surah,
    required this.allSurahs,
    required this.onReturn,
    this.autoNextSurah = true,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = Theme.of(context).textTheme.bodyLarge?.color;
    final subTextColor = Theme.of(context).textTheme.bodyMedium?.color;

    return GestureDetector(
      onTap: () async {
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder:
                (_) => SurahDetailsScreen(
                  surah: surah,
                  allSurahs: allSurahs,
                  autoNextSurah: autoNextSurah,
                ),
          ),
        );
        onReturn();
      },
      child: Container(
        margin: EdgeInsets.only(bottom: 14.h),
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(18.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            _buildNumberBadge(isDark),
            SizedBox(width: 16.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    surah.englishName,
                    style: TextStyle(
                      color: textColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 18.sp,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    '${surah.ayahs} ${'ayahs'.tr()}',
                    style: TextStyle(color: subTextColor, fontSize: 13.sp),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: () async {
                await LocalStorageService.addBookmark(
                  BookmarkModel(
                    surahNumber: surah.number,
                    surahName: surah.name,
                    englishName: surah.englishName,
                  ),
                );
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('${surah.name} ${'added_to_bookmarks'.tr()}'),
                  ),
                );
              },
              icon: Icon(
                Icons.bookmark_add,
                color: isDark ? Colors.white70 : const Color(0xff014D40),
              ),
            ),
            SizedBox(width: 8.w),
            Flexible(
              child: Text(
                surah.name,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.end,
                style: TextStyle(
                  color: textColor,
                  fontSize: 24.sp,
                  fontFamily: 'Amiri',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNumberBadge(bool isDark) {
    return Container(
      width: 48.w,
      height: 48.w,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xff014D40) : const Color(0xffE7F6F2),
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Center(
        child: Text(
          surah.number.toString(),
          style: TextStyle(
            color: isDark ? Colors.white : const Color(0xff014D40),
            fontWeight: FontWeight.bold,
            fontSize: 16.sp,
          ),
        ),
      ),
    );
  }
}
