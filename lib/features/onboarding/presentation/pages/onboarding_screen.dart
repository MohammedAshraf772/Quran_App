import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/app_router.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/app_button.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final title = tr('app_name');
    final subtitle = tr('onboarding_subtitle');
    final cta = tr('get_started');
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isCompact = constraints.maxHeight < 680;
            final bannerHeight = isCompact ? 170.0 : 250.0;
            return SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(height: isCompact ? 8.h : 24.h),
                  Container(
                    height: bannerHeight,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: const Color(0xFF0C5E4F),
                      borderRadius: BorderRadius.circular(28.r),
                    ),
                    child: Center(
                      child: Image.asset(
                        AppAssets.quran,
                        height: bannerHeight * 0.6,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                  SizedBox(height: 20.h),
                  Text(
                    title == 'app_name' ? 'Hafiz' : title,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: isCompact ? 26.sp : 32.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 10.h),
                  Text(
                    subtitle == 'onboarding_subtitle'
                        ? 'Learn Quran and Recite everyday'
                        : subtitle,
                    textAlign: TextAlign.center,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 15.sp,
                      height: 1.5,
                    ),
                  ),
                  SizedBox(height: 24.h),
                  AppButton(
                    title: cta == 'get_started' ? 'Get Started' : cta,
                    onTap: () => context.go(AppRoutes.home),
                  ),
                  SizedBox(height: 16.h),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
