import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../data/models/ayah_model.dart';
import '../utils/basmala_helper.dart';

class MushafPageBody extends StatelessWidget {
  final List<AyahModel> ayahs;
  final int surahNumber;
  final int currentAyahIndex;
  final int globalStartIndex;
  final Color accentColor;
  final Color backgroundColor;
  final Color textColor;

  const MushafPageBody({
    super.key,
    required this.ayahs,
    required this.surahNumber,
    required this.currentAyahIndex,
    required this.globalStartIndex,
    required this.accentColor,
    required this.backgroundColor,
    required this.textColor,
  });

  List<InlineSpan> _buildSpans() {
    final spans = <InlineSpan>[];
    for (var i = 0; i < ayahs.length; i++) {
      final ayah = ayahs[i];
      if (BasmalaHelper.shouldSkipAyah(
        ayah: ayah,
        surahNumber: surahNumber,
        indexInPage: i,
      )) {
        continue;
      }

      final text = BasmalaHelper.ayahTextForDisplay(
        ayah: ayah,
        surahNumber: surahNumber,
        indexInPage: i,
      );
      if (text.isEmpty) continue;

      final isCurrentSurahPlaying = currentAyahIndex > 0;
      final active =
          isCurrentSurahPlaying && (globalStartIndex + i) == currentAyahIndex;

      spans.add(
        TextSpan(
          text: '$text ',
          style: TextStyle(
            color: active ? const Color(0xFF0A7B65) : textColor,
            fontWeight: active ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      );
      spans.add(
        WidgetSpan(
          alignment: PlaceholderAlignment.middle,
          child: Container(
            margin: EdgeInsets.symmetric(horizontal: 2.w),
            padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 1.h),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: accentColor.withValues(alpha: 0.75)),
            ),
            child: Text(
              '${ayah.numberInSurah}',
              style: TextStyle(
                fontFamily: 'Amiri',
                fontSize: 10.sp,
                fontWeight: FontWeight.w700,
                color: accentColor,
              ),
            ),
          ),
        ),
      );
      spans.add(const TextSpan(text: ' '));
    }
    return spans.isEmpty
        ? [
          TextSpan(
            text: 'لا توجد آيات متاحة',
            style: TextStyle(color: textColor),
          ),
        ]
        : spans;
  }

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: backgroundColor,
          border: Border.all(color: accentColor.withValues(alpha: 0.45)),
          borderRadius: BorderRadius.circular(10.r),
        ),
        child: Align(
          alignment: Alignment.topCenter,
          child: Text.rich(
            TextSpan(
              style: TextStyle(
                fontFamily: 'Amiri',
                fontSize: 24.sp,
                height: 2.05,
                color: textColor,
              ),
              children: _buildSpans(),
            ),
            textAlign: TextAlign.justify,
          ),
        ),
      ),
    );
  }
}
