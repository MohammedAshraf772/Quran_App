import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:quran_app/core/services/local_storage_service.dart';
import 'package:quran_app/features/bookmark/bookmark_model.dart';
import 'package:quran_app/features/home/presentation/widgets/surah_title.dart';
import 'package:quran_app/features/quran/presentation/cubit/quran_cubit.dart';
import 'package:quran_app/features/quran/presentation/cubit/quran_state.dart';

class BookmarkScreen extends StatefulWidget {
  const BookmarkScreen({super.key});

  @override
  State<BookmarkScreen> createState() => _BookmarkScreenState();
}

class _BookmarkScreenState extends State<BookmarkScreen> {
  List<BookmarkModel> _bookmarks = const [];

  @override
  void initState() {
    super.initState();
    _loadBookmarks();
  }

  Future<void> _loadBookmarks() async {
    final loaded = await LocalStorageService.getBookmarks();
    if (!mounted) return;
    setState(() {
      _bookmarks = loaded;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'bookmarks'.tr(),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
      ),
      body: BlocBuilder<QuranCubit, QuranState>(
        builder: (context, state) {
          if (state is QuranLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is QuranLoaded) {
            final bookmarkedIds = _bookmarks.map((b) => b?.surahNumber).toSet();
            final bookmarkedSurahs =
                state.surahs
                    .where((surah) => bookmarkedIds.contains(surah.number))
                    .toList();

            if (bookmarkedSurahs.isEmpty) {
              return _buildEmptyState(context);
            }

            return ListView.builder(
              padding: EdgeInsets.all(16.w),
              itemCount: bookmarkedSurahs.length,
              itemBuilder: (context, index) {
                final surah = bookmarkedSurahs[index];
                return Stack(
                  children: [
                    SurahTile(
                      surah: surah,
                      allSurahs: state.surahs,
                      autoNextSurah: false,
                      onReturn: _loadBookmarks,
                    ),
                    Positioned(
                      top: 8.h,
                      right: 8.w,
                      child: IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () async {
                          await LocalStorageService.removeBookmark(
                            surah.number,
                          );
                          await _loadBookmarks();
                        },
                      ),
                    ),
                  ],
                );
              },
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.bookmark_border,
            size: 90.sp,
            color: Theme.of(context).textTheme.bodyMedium?.color,
          ),
          SizedBox(height: 16.h),
          Text(
            'no_bookmarks'.tr(),
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).textTheme.bodyLarge?.color,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            'no_bookmarks_subtitle'.tr(),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Theme.of(context).textTheme.bodyMedium?.color,
            ),
          ),
        ],
      ),
    );
  }
}
