import '../datasource/quran_remote_datasource.dart';
import '../models/ayah_model.dart';
import '../models/surah_model.dart';

class QuranRepository {
  final QuranRemoteDataSource _remoteDataSource;

  QuranRepository(this._remoteDataSource);

  Future<List<SurahModel>> getSurahs() => _remoteDataSource.getSurahs();

  Future<List<AyahModel>> getSurahDetails(int number) =>
      _remoteDataSource.getSurahDetails(number);

  Future<String> getTafsir(int surahNumber, int ayahNumber) =>
      _remoteDataSource.getTafsir(surahNumber, ayahNumber);
}
