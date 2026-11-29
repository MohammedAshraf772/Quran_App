import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/services/local_storage_service.dart';
import '../../../bookmark/bookmark_screen.dart';
import '../../../profail/presentation/pages/profile_screen.dart';
import '../../../quran/data/models/surah_model.dart';
import '../../../quran/presentation/cubit/quran_cubit.dart';
import '../../../quran/presentation/cubit/quran_state.dart';
import '../../../surah_details/presentation/pages/surah_details_screen.dart';
import '../widgets/surah_title.dart';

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
  int _lastReadPage = 1;
  int _lastReadSurahNumber = 1;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadLastRead();
    });
  }

  Future<void> _loadLastRead() async {
    final data = LocalStorageService.getLastRead();
    if (!mounted) return;
    setState(() {
      _lastReadSurah = data['surahName']?.toString() ?? '';
      _lastReadAyah = (data['ayahNumber'] as int?) ?? 1;
      _lastReadPage = (data['pageNumber'] as int?) ?? 1;
      _lastReadAyahText = data['ayahText']?.toString() ?? '';
      _lastReadSurahNumber = (data['surahNumber'] as int?) ?? 1;
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      bottomNavigationBar: _buildBottomBar(context),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 18.h),
              _buildHeader(context),
              SizedBox(height: 28.h),
              _buildSearchField(context),
              SizedBox(height: 28.h),
              if (_searchController.text.isEmpty) _buildLastReadCard(context),
              SizedBox(height: 30.h),
              Text(
                'surah'.tr(),
                style: TextStyle(
                  color: Theme.of(context).textTheme.bodyMedium?.color,
                  fontSize: 22.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 24.h),
              Expanded(child: _buildSurahsSection(context)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomBar(BuildContext context) {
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
          _buildNavItem(context, Icons.home_filled, 0),
          _buildNavItem(context, Icons.bookmark, 1),
          _buildNavItem(context, Icons.person, 2),
        ],
      ),
    );
  }

  Widget _buildNavItem(BuildContext context, IconData icon, int index) {
    return GestureDetector(
      onTap: () async {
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
        setState(() {
          _currentIndex = index;
        });
      },
      child: Icon(
        icon,
        color: _currentIndex == index ? Colors.white : Colors.white70,
        size: 28.sp,
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'assalamualaikum'.tr(),
              style: TextStyle(color: AppColors.textSecondary, fontSize: 18.sp),
            ),
            SizedBox(height: 8.h),
          ],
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

  Widget _buildSearchField(BuildContext context) {
    return Container(
      height: 60.h,
      padding: EdgeInsets.symmetric(horizontal: 18.w),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: TextField(
        controller: _searchController,
        onChanged: (_) => setState(() {}),
        style: TextStyle(color: Theme.of(context).textTheme.bodyLarge?.color),
        decoration: InputDecoration(
          border: InputBorder.none,
          hintText: 'search_surah'.tr(),
          hintStyle: TextStyle(
            color: Theme.of(context).textTheme.bodyMedium?.color,
          ),
          prefixIcon: Icon(
            Icons.search,
            color: Theme.of(context).textTheme.bodyMedium?.color,
          ),
          suffixIcon:
              _searchController.text.isEmpty
                  ? null
                  : IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      _searchController.clear();
                      setState(() {});
                    },
                  ),
        ),
      ),
    );
  }

  Widget _buildLastReadCard(BuildContext context) {
    return GestureDetector(
      onTap: () {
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
                (_) =>
                    SurahDetailsScreen(surah: surah, allSurahs: state.surahs),
          ),
        );
      },
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(24.w),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30.r),
          gradient: const LinearGradient(
            colors: [Color(0xFF015248), Color(0xFF0A7B65)],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.menu_book, color: Colors.white70),
                SizedBox(width: 8.w),
                Text(
                  'last_read'.tr(),
                  style: const TextStyle(color: Colors.white70),
                ),
              ],
            ),
            SizedBox(height: 20.h),
            Text(
              _lastReadSurah,
              style: TextStyle(
                color: Colors.white,
                fontSize: 24.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 10.h),
            Text(
              '${'ayah'.tr()} $_lastReadAyah',
              style: const TextStyle(color: Colors.white70),
            ),
            SizedBox(height: 10.h),
            Text(
              _lastReadAyahText,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textDirection: Directionality.of(context),
              style: TextStyle(
                color: Colors.white,
                fontSize: 16.sp,
                height: 1.8,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSurahsSection(BuildContext context) {
    return BlocBuilder<QuranCubit, QuranState>(
      builder: (context, state) {
        if (state is QuranLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state is QuranError) {
          return Center(child: Text(state.message));
        }
        if (state is QuranLoaded) {
          final query = _normalizeArabic(_searchController.text.trim());
          final surahs =
              query.isEmpty
                  ? state.surahs
                  : state.surahs.where((surah) {
                    return _normalizeArabic(surah.name).contains(query) ||
                        _normalizeArabic(surah.englishName).contains(query) ||
                        _normalizeArabic(
                          surah.englishNameTranslation,
                        ).contains(query) ||
                        surah.number.toString().contains(query);
                  }).toList();

          if (surahs.isEmpty) {
            return Center(
              child: Text(
                'no_results'.tr(),
                style: TextStyle(
                  fontSize: 18.sp,
                  color: Theme.of(context).textTheme.bodyLarge?.color,
                ),
              ),
            );
          }

          return ListView.separated(
            padding: EdgeInsets.only(bottom: 20.h),
            itemCount: surahs.length,
            separatorBuilder: (_, __) => SizedBox(height: 16.h),
            itemBuilder: (context, index) {
              final SurahModel surah = surahs[index];
              return SurahTile(
                surah: surah,
                allSurahs: state.surahs,
                onReturn: _loadLastRead,
              );
            },
          );
        }
        return const SizedBox.shrink();
      },
    );
  }

  String _normalizeArabic(String text) {
    return text
        .toLowerCase()
        .replaceAll(RegExp(r'[أإآا]'), 'ا')
        .replaceAll('ة', 'ه')
        .replaceAll('ى', 'ي')
        .replaceAll(RegExp(r'[\u064B-\u065F\u0670\u0640]'), '');
  }
}
