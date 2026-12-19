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
      resizeToAvoidBottomInset: true,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      bottomNavigationBar: _buildBottomBar(),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isCompact = constraints.maxHeight < 650;
            return SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: 20.w,
                vertical: isCompact ? 12.h : 18.h,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(context, isCompact),
                  SizedBox(height: isCompact ? 12.h : 20.h),
                  HomeSearchField(
                    controller: _searchController,
                    onChanged: (_) => setState(() {}),
                    onClear: () {
                      _searchController.clear();
                      setState(() {});
                    },
                  ),
                  SizedBox(height: isCompact ? 12.h : 20.h),
                  if (_searchController.text.isEmpty)
                    LastReadCard(
                      surahName: _lastReadSurah,
                      ayahNumber: _lastReadAyah,
                      ayahText: _lastReadAyahText,
                      onTap: () => _openLastRead(context),
                    ),
                  SizedBox(height: isCompact ? 14.h : 22.h),
                  Text(
                    'surah'.tr(),
                    style: TextStyle(
                      color: Theme.of(context).textTheme.bodyMedium?.color,
                      fontSize: isCompact ? 18.sp : 22.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: isCompact ? 10.h : 14.h),
                  SizedBox(
                    height: (constraints.maxHeight * 0.55).clamp(240.0, 520.0),
                    child: HomeSurahList(
                      query: _searchController.text,
                      onReturnFromDetails: _loadLastRead,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, bool isCompact) {
    final boxSize = isCompact ? 44.0 : 56.0;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'assalamualaikum'.tr(),
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: isCompact ? 15.sp : 18.sp,
          ),
        ),
        Container(
          width: boxSize,
          height: boxSize,
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(16.r),
          ),
          child: Icon(
            Icons.notifications_none,
            size: isCompact ? 22.sp : 28.sp,
          ),
        ),
      ],
    );
  }

  Widget _buildBottomBar() {
    return Container(
      margin: EdgeInsets.fromLTRB(20.w, 0, 20.w, 14.h),
      height: 64.h,
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(24.r),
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
        size: 26.sp,
      ),
    );
  }
}
