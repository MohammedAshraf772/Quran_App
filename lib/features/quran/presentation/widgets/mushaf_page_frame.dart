import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../data/models/ayah_model.dart';
import '../utils/basmala_helper.dart';
import 'mushaf_basmala_bar.dart';
import 'mushaf_header.dart';
import 'mushaf_page_body.dart';

class MushafPageFrame extends StatelessWidget {
  final String surahName;
  final int surahNumber;
  final int pageNumber;
  final List<AyahModel> ayahs;
  final int currentAyahIndex;
  final int globalStartIndex;
  final VoidCallback? onBackPressed;

  const MushafPageFrame({
    super.key,
    required this.surahName,
    required this.surahNumber,
    required this.pageNumber,
    required this.ayahs,
    this.currentAyahIndex = -1,
    this.globalStartIndex = 0,
    this.onBackPressed,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accentColor =
        isDark ? const Color(0xFFC9A86A) : const Color(0xFF8C6D3F);
    final backgroundColor =
        isDark ? const Color(0xFF141816) : const Color(0xFFFAF6EC);
    final textColor =
        isDark ? const Color(0xFFEDEAE2) : const Color(0xFF1E1E1E);

    final showBasmala = BasmalaHelper.shouldShowBar(
      surahNumber: surahNumber,
      pageNumber: pageNumber,
      ayahs: [],
    );

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
        child: Column(
          children: [
            MushafHeader(
              surahName: surahName,
              accentColor: accentColor,
              onBackPressed: onBackPressed,
            ),
            if (showBasmala) ...[
              SizedBox(height: 4.h),
              MushafBasmalaBar(
                accentColor: accentColor,
                backgroundColor: backgroundColor,
              ),
            ],
            SizedBox(height: 6.h),
            MushafPageBody(
              ayahs: ayahs,
              surahNumber: surahNumber,
              currentAyahIndex: currentAyahIndex,
              globalStartIndex: globalStartIndex,
              accentColor: accentColor,
              backgroundColor: backgroundColor,
              textColor: textColor,
            ),
          ],
        ),
      ),
    );
  }
}
