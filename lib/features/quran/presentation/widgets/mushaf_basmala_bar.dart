import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../utils/basmala_helper.dart';

class MushafBasmalaBar extends StatelessWidget {
  final Color accentColor;
  final Color backgroundColor;
  final String basmala;
  const MushafBasmalaBar({
    super.key,
    required this.accentColor,
    required this.backgroundColor,
    this.basmala = BasmalaHelper.defaultBasmala,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final boxBg = isDark ? const Color(0xFF0E2A33) : const Color(0xFFF3EAD6);
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 7.h),
      decoration: BoxDecoration(
        color: boxBg,
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(color: accentColor, width: 1.2),
      ),
      child: Text(
        basmala,
        textAlign: TextAlign.center,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontFamily: 'Amiri',
          fontSize: 19.sp,
          height: 1.35,
          fontWeight: FontWeight.w700,
          color: isDark ? Colors.white : accentColor,
        ),
      ),
    );
  }
}
