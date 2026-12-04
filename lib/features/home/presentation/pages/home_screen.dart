import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/services/local_storage_service.dart';
import '../../../bookmark/bookmark_screen.dart';
import '../../../profail/presentation/pages/profile_screen.dart';
import '../../../quran/presentation/cubit/quran_cubit.dart';
import '../../../quran/presentation/cubit/quran_state.dart';
import '../../../surah_details/presentation/pages/surah_details_screen.dart';
import '../widgets/home_search_field.dart';
import '../widgets/home_surah_list.dart';
import '../widgets/last_read_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  int _currentIndex = 0;
  String _lastReadSurah = '';
  String _lastReadAyahText = '';
  int _lastReadAyah = 1;
  int _lastReadSurahNumber = 1;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadLastRead());
  }

  Future<void> _loadLastRead() async {
    final data = LocalStorageService.getLastRead();
    if (!mounted) return;
    setState(() {
      _lastReadSurah = data['surahName']?.toString() ?? '';
      _lastReadAyah = (data['ayahNumber'] as int?) ?? 1;
      _lastReadAyahText = data['ayahText']?.toString() ?? '';
      _lastReadSurahNumber = (data['surahNumber'] as int?) ?? 1;
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openLastRead(BuildContext context) {
    final state = context.read<QuranCubit>().state;
    if (state is! QuranLoaded || state.surahs.isEmpty) return;

    final surah = state.surahs.firstWhere(
      (s) => s.number == _lastReadSurahNumber,
      orElse: () => state.surahs.first,
    );

    Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (_) => SurahDetailsScreen(surah: surah, allSurahs: state.surahs),
      ),
    );
  }

  Future<void> _onNavTap(int index) async {
    if (index == 1) {
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const BookmarkScreen()),
      );
      return;
    }
    if (index == 2) {
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const ProfileScreen()),
      );
      return;
    }
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      bottomNavigationBar: _buildBottomBar(),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 18.h),
              _buildHeader(context),
              SizedBox(height: 24.h),
              HomeSearchField(
                controller: _searchController,
                onChanged: (_) => setState(() {}),
                onClear: () {
                  _searchController.clear();
                  setState(() {});
                },
              ),
              SizedBox(height: 24.h),
              if (_searchController.text.isEmpty)
                LastReadCard(
                  surahName: _lastReadSurah,
                  ayahNumber: _lastReadAyah,
                  ayahText: _lastReadAyahText,
                  onTap: () => _openLastRead(context),
                ),
              SizedBox(height: 24.h),
              Text(
                'surah'.tr(),
                style: TextStyle(
                  color: Theme.of(context).textTheme.bodyMedium?.color,
                  fontSize: 22.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 18.h),
              Expanded(
                child: HomeSurahList(
                  query: _searchController.text,
                  onReturnFromDetails: _loadLastRead,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'assalamualaikum'.tr(),
          style: TextStyle(color: AppColors.textSecondary, fontSize: 18.sp),
        ),
        Container(
          width: 56.w,
          height: 56.w,
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(18.r),
          ),
          child: Icon(Icons.notifications_none, size: 28.sp),
        ),
      ],
    );
  }

  Widget _buildBottomBar() {
    return Container(
      margin: EdgeInsets.only(left: 24.w, right: 24.w, bottom: 24.h),
      height: 74.h,
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(28.r),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _navIcon(Icons.home_filled, 0),
          _navIcon(Icons.bookmark, 1),
          _navIcon(Icons.person, 2),
        ],
      ),
    );
  }

  Widget _navIcon(IconData icon, int index) {
    return GestureDetector(
      onTap: () => _onNavTap(index),
      child: Icon(
        icon,
        color: _currentIndex == index ? Colors.white : Colors.white70,
        size: 28.sp,
      ),
    );
  }
}
