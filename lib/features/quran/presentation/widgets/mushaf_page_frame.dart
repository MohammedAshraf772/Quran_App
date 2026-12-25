import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../data/models/ayah_model.dart';

class MushafPageFrame extends StatelessWidget {
  final String surahName;
  final int surahNumber;
  final int pageNumber;
  final List<AyahModel> ayahs;
  final int currentAyahIndex;
  final int globalStartIndex;
  final VoidCallback? onBackPressed;
  final String basmala;

  const MushafPageFrame({
    super.key,
    required this.surahName,
    required this.surahNumber,
    required this.pageNumber,
    required this.ayahs,
    this.currentAyahIndex = -1,
    this.globalStartIndex = 0,
    this.onBackPressed,
    this.basmala = 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
  });

  bool get _shouldShowBasmala => surahNumber != 9 && pageNumber == 1;

  String _cleanFirstAyahText(String rawText) {
    final trimmed = rawText.trim();
    if (surahNumber == 1) return trimmed;

    const variants = [
      'بسم الله الرحمن الرحيم',
      'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
      'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ',
    ];

    for (final v in variants) {
      if (trimmed.startsWith(v)) {
        return trimmed.substring(v.length).trim();
      }
    }
    return trimmed;
  }

  List<InlineSpan> _buildSpans(
    BuildContext context,
    Color accent,
    Color textColor,
  ) {
    final spans = <InlineSpan>[];

    for (var i = 0; i < ayahs.length; i++) {
      final ayah = ayahs[i];
      final dynamic rawAyah = ayah;
      final rawText = (rawAyah.text ?? ayah.toString()).toString();
      final verseText = i == 0 ? _cleanFirstAyahText(rawText) : rawText.trim();
      if (verseText.isEmpty) continue;

      final ayahNum = _extractAyahNumber(rawAyah, fallback: i + 1);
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
                color: accent.withValues(alpha: 0.75),
                width: 1,
              ),
            ),
            child: Text(
              '$ayahNum',
              style: TextStyle(
                fontFamily: 'Amiri',
                fontSize: 10.sp,
                fontWeight: FontWeight.w700,
                color: accent,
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

  int _extractAyahNumber(dynamic ayah, {required int fallback}) {
    try {
      final numValue = ayah.number ?? ayah.ayahNumber ?? ayah.id;
      if (numValue is int) return numValue;
      if (numValue != null)
        return int.tryParse(numValue.toString()) ?? fallback;
    } catch (_) {}
    return fallback;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final frameColor =
        isDark ? const Color(0xFFC9A86A) : const Color(0xFF8C6D3F);
    final bgColor = isDark ? const Color(0xFF141816) : const Color(0xFFFAF6EC);
    final textColor =
        isDark ? const Color(0xFFEDEAE2) : const Color(0xFF1E1E1E);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
              decoration: BoxDecoration(
                color: frameColor.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(8.r),
                border: Border.all(color: frameColor.withValues(alpha: 0.75)),
              ),
              child: Row(
                children: [
                  if (onBackPressed != null)
                    SizedBox(
                      width: 28.w,
                      height: 28.w,
                      child: IconButton(
                        padding: EdgeInsets.zero,
                        onPressed: onBackPressed,
                        icon: Icon(
                          Icons.arrow_back_ios_new,
                          size: 15.sp,
                          color: frameColor,
                        ),
                      ),
                    )
                  else
                    SizedBox(width: 28.w),
                  Expanded(
                    child: Text(
                      surahName,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Amiri',
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w700,
                        color: frameColor,
                      ),
                    ),
                  ),
                  SizedBox(width: 28.w),
                ],
              ),
            ),
            if (_shouldShowBasmala) ...[
              SizedBox(height: 4.h),
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(vertical: 3.h),
                decoration: BoxDecoration(
                  color: bgColor,
                  border: Border(
                    bottom: BorderSide(
                      color: frameColor.withValues(alpha: 0.35),
                    ),
                  ),
                ),
                child: Text(
                  basmala,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Amiri',
                    fontSize: 18.sp,
                    height: 1.3,
                    fontWeight: FontWeight.w600,
                    color: frameColor,
                  ),
                ),
              ),
            ],
            SizedBox(height: 6.h),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(
                      horizontal: 10.w,
                      vertical: 8.h,
                    ),
                    decoration: BoxDecoration(
                      color: bgColor,
                      border: Border.all(
                        color: frameColor.withValues(alpha: 0.45),
                      ),
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.topCenter,
                      child: SizedBox(
                        width: (constraints.maxWidth - 20.w).clamp(
                          120.0,
                          900.0,
                        ),
                        child: Text.rich(
                          TextSpan(
                            style: TextStyle(
                              fontFamily: 'Amiri',
                              fontSize: 22.sp,
                              height: 1.75,
                              color: textColor,
                            ),
                            children: _buildSpans(
                              context,
                              frameColor,
                              textColor,
                            ),
                          ),
                          textAlign: TextAlign.justify,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
