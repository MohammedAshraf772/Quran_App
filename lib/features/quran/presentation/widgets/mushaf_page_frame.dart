import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../data/models/ayah_model.dart';
import '../model/mushaf_page_block.dart';
import '../utils/basmala_helper.dart';
import 'mushaf_basmala_bar.dart';
import 'mushaf_header.dart';
import 'mushaf_page_body.dart';

class MushafPageFrame extends StatelessWidget {
  final String surahName;
  final int surahNumber;
  final int pageNumber;
  final List<AyahModel> ayahs;
  final List<MushafPageBlock>? blocks;
  final int currentAyahIndex;
  final int globalStartIndex;
  final VoidCallback? onBackPressed;

  const MushafPageFrame({
    super.key,
    required this.surahName,
    required this.surahNumber,
    required this.pageNumber,
    required this.ayahs,
    this.blocks,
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

    final pageBlocks =
        (blocks != null && blocks!.isNotEmpty)
            ? blocks!
            : [
              MushafPageBlock(
                surahNumber: surahNumber,
                surahName: surahName,
                ayahs: ayahs,
                isSurahStart:
                    ayahs.isNotEmpty && ayahs.first.numberInSurah == 1,
              ),
            ];

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
        child: ListView.separated(
          itemCount: pageBlocks.length,
          separatorBuilder: (_, __) => SizedBox(height: 12.h),
          itemBuilder: (context, index) {
            final block = pageBlocks[index];
            final showBasmala = BasmalaHelper.shouldShowBar(
              surahNumber: block.surahNumber,
              pageNumber: pageNumber,
              ayahs: block.ayahs,
              isSurahStart: block.isSurahStart,
            );

            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                MushafHeader(
                  surahName: block.surahName,
                  accentColor: accentColor,
                  onBackPressed: index == 0 ? onBackPressed : null,
                ),
                if (showBasmala) ...[
                  SizedBox(height: 6.h),
                  MushafBasmalaBar(
                    accentColor: accentColor,
                    backgroundColor: backgroundColor,
                  ),
                ],
                SizedBox(height: 6.h),
                MushafPageBody(
                  ayahs: block.ayahs,
                  surahNumber: block.surahNumber,
                  currentAyahIndex: currentAyahIndex,
                  globalStartIndex: globalStartIndex,
                  accentColor: accentColor,
                  backgroundColor: backgroundColor,
                  textColor: textColor,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
