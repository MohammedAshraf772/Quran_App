import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class LastReadCard extends StatelessWidget {
  final String surahName;
  final int ayahNumber;
  final String ayahText;
  final VoidCallback onTap;

  const LastReadCard({
    super.key,
    required this.surahName,
    required this.ayahNumber,
    required this.ayahText,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(24.w),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30.r),
          gradient: const LinearGradient(
            colors: [Color(0xFF015248), Color(0xFF0A7B65)],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.menu_book, color: Colors.white70),
                SizedBox(width: 8.w),
                Text(
                  'last_read'.tr(),
                  style: const TextStyle(color: Colors.white70),
                ),
              ],
            ),
            SizedBox(height: 18.h),
            Text(
              surahName,
              style: TextStyle(
                color: Colors.white,
                fontSize: 24.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              '${'ayah'.tr()} $ayahNumber',
              style: const TextStyle(color: Colors.white70),
            ),
            SizedBox(height: 8.h),
            Text(
              ayahText,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textDirection: Directionality.of(context),
              style: TextStyle(
                color: Colors.white,
                fontSize: 16.sp,
                height: 1.8,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
