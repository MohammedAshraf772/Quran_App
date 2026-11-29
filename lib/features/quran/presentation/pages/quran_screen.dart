import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../home/presentation/widgets/surah_title.dart';
import '../../data/models/surah_model.dart';
import '../cubit/quran_cubit.dart';
import '../cubit/quran_state.dart';

class QuranScreen extends StatefulWidget {
  const QuranScreen({super.key});

  @override
  State<QuranScreen> createState() => _QuranScreenState();
}

class _QuranScreenState extends State<QuranScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textColor = Theme.of(context).textTheme.bodyLarge?.color;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        centerTitle: true,
        title: Text('quran'.tr(), style: TextStyle(color: textColor)),
      ),
      body: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          children: [
            _buildSearchField(context),
            SizedBox(height: 20.h),
            Expanded(child: _buildSurahList()),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchField(BuildContext context) {
    return TextField(
      controller: _searchController,
      onChanged: (value) => context.read<QuranCubit>().searchSurah(value),
      style: TextStyle(color: Theme.of(context).textTheme.bodyLarge?.color),
      decoration: InputDecoration(
        hintText: 'search_surah'.tr(),
        hintStyle: const TextStyle(color: Colors.grey),
        filled: true,
        fillColor: AppColors.cardColor,
        prefixIcon: const Icon(Icons.search, color: Colors.grey),
        suffixIcon: ValueListenableBuilder<TextEditingValue>(
          valueListenable: _searchController,
          builder: (context, value, _) {
            if (value.text.isEmpty) return const SizedBox.shrink();
            return IconButton(
              onPressed: () {
                _searchController.clear();
                context.read<QuranCubit>().searchSurah('');
              },
              icon: const Icon(Icons.clear, color: Colors.grey),
            );
          },
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16.r),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _buildSurahList() {
    return BlocBuilder<QuranCubit, QuranState>(
      builder: (context, state) {
        if (state is QuranLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state is QuranError) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  state.message,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Theme.of(context).textTheme.bodyLarge?.color,
                  ),
                ),
                SizedBox(height: 12.h),
                ElevatedButton(
                  onPressed: () => context.read<QuranCubit>().getSurahs(),
                  child: Text('retry'.tr()),
                ),
              ],
            ),
          );
        }

        if (state is QuranLoaded) {
          if (state.surahs.isEmpty) {
            return Center(
              child: Text(
                'no_results'.tr(),
                style: TextStyle(
                  color: Theme.of(context).textTheme.bodyLarge?.color,
                ),
              ),
            );
          }

          return ListView.builder(
            itemCount: state.surahs.length,
            itemBuilder: (context, index) {
              final SurahModel surah = state.surahs[index];
              return SurahTile(
                surah: surah,
                allSurahs: state.surahs,
                onReturn: () {},
              );
            },
          );
        }

        return const SizedBox.shrink();
      },
    );
  }
}
