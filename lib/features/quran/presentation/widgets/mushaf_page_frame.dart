import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class MushafHeader extends StatelessWidget {
  final String surahName;
  final Color accentColor;
  final VoidCallback? onBackPressed;

  const MushafHeader({
    super.key,
    required this.surahName,
    required this.accentColor,
    this.onBackPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: accentColor.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: accentColor.withValues(alpha: 0.75)),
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
                  color: accentColor,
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
                color: accentColor,
              ),
            ),
          ),
          SizedBox(width: 28.w),
        ],
      ),
    );
  }
}
