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
      final verseText = BasmalaHelper.cleanAyahText(
        ayah: ayah,
        surahNumber: surahNumber,
        isFirstInList: i == 0,
      );
      if (verseText.isEmpty) continue;
      final isCurrent = (globalStartIndex + i) == currentAyahIndex;
      spans.add(
        TextSpan(
          text: '$verseText ',
          style: TextStyle(
            color: isCurrent ? const Color(0xFF0A7B65) : textColor,
            fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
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
              border: Border.all(
                color: accentColor.withValues(alpha: 0.75),
                width: 1,
              ),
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
    if (spans.isEmpty) {
      spans.add(
        TextSpan(
          text: 'لا توجد آيات متاحة',
          style: TextStyle(color: textColor),
        ),
      );
    }
    return spans;
  }

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: LayoutBuilder(
        builder: (context, constraints) {
          return Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
            decoration: BoxDecoration(
              color: backgroundColor,
              border: Border.all(color: accentColor.withValues(alpha: 0.45)),
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.topCenter,
              child: SizedBox(
                width: (constraints.maxWidth - 20.w).clamp(120.0, 900.0),
                child: Text.rich(
                  TextSpan(
                    style: TextStyle(
                      fontFamily: 'Amiri',
                      fontSize: 22.sp,
                      height: 1.75,
                      color: textColor,
                    ),
                    children: _buildSpans(),
                  ),
                  textAlign: TextAlign.justify,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
