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
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(vertical: 3.h),
      decoration: BoxDecoration(
        color: backgroundColor,
        border: Border(
          bottom: BorderSide(color: accentColor.withValues(alpha: 0.35)),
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
          color: accentColor,
        ),
      ),
    );
  }
}
