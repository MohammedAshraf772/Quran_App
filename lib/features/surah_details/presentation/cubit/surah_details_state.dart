import '../../../quran/data/models/ayah_model.dart';
import '../../../quran/presentation/model/mushaf_page_block.dart';

class SurahDetailsState {
  final bool isLoading;
  final List<AyahModel> ayahs;
  final List<List<AyahModel>> pages;
  final List<int> pageNumbers;
  final int currentPageIndex;
  final String? errorMessage;
  final Map<int, List<MushafPageBlock>> pageBlocks;

  const SurahDetailsState({
    this.isLoading = true,
    this.ayahs = const [],
    this.pages = const [],
    this.pageNumbers = const [],
    this.currentPageIndex = 0,
    this.errorMessage,
    this.pageBlocks = const {},
  });

  SurahDetailsState copyWith({
    bool? isLoading,
    List<AyahModel>? ayahs,
    List<List<AyahModel>>? pages,
    List<int>? pageNumbers,
    int? currentPageIndex,
    String? errorMessage,
    Map<int, List<MushafPageBlock>>? pageBlocks,
  }) {
    return SurahDetailsState(
      isLoading: isLoading ?? this.isLoading,
      ayahs: ayahs ?? this.ayahs,
      pages: pages ?? this.pages,
      pageNumbers: pageNumbers ?? this.pageNumbers,
      currentPageIndex: currentPageIndex ?? this.currentPageIndex,
      errorMessage: errorMessage,
      pageBlocks: pageBlocks ?? this.pageBlocks,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SurahDetailsState &&
        other.isLoading == isLoading &&
        other.ayahs == ayahs &&
        other.pages == pages &&
        other.pageNumbers == pageNumbers &&
        other.currentPageIndex == currentPageIndex &&
        other.errorMessage == errorMessage &&
        other.pageBlocks == pageBlocks;
  }

  @override
  int get hashCode => Object.hash(
    isLoading,
    ayahs,
    pages,
    pageNumbers,
    currentPageIndex,
    errorMessage,
    pageBlocks,
  );
}
