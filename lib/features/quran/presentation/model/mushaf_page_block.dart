import '../../data/models/ayah_model.dart';

class MushafPageBlock {
  final int surahNumber;
  final String surahName;
  final List<AyahModel> ayahs;
  final bool isSurahStart;

  const MushafPageBlock({
    required this.surahNumber,
    required this.surahName,
    required this.ayahs,
    required this.isSurahStart,
  });
}
