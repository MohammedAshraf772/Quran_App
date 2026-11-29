import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../features/bookmark/ayah_bookmark_model.dart';
import '../../features/bookmark/bookmark_model.dart';

class LocalStorageService {
  static late SharedPreferences _prefs;

  static const _bookmarksKey = 'bookmarks';
  static const _ayahBookmarksKey = 'ayah_bookmarks';
  static const _lastSurahNumberKey = 'last_surah_number';
  static const _lastSurahNameKey = 'last_surah_name';
  static const _lastAyahNumberKey = 'last_ayah_number';
  static const _lastPageNumberKey = 'last_page_number';
  static const _lastAyahTextKey = 'last_ayah_text';
  static const _themeKey = 'is_dark_mode';
  static const _languageKey = 'language_code';

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  static Future<void> saveLastRead({
    required int surahNumber,
    required String surahName,
    required int ayahNumber,
    required int pageNumber,
    required String ayahText,
  }) async {
    await _prefs.setInt(_lastSurahNumberKey, surahNumber);
    await _prefs.setString(_lastSurahNameKey, surahName);
    await _prefs.setInt(_lastAyahNumberKey, ayahNumber);
    await _prefs.setInt(_lastPageNumberKey, pageNumber);
    await _prefs.setString(_lastAyahTextKey, ayahText);
  }

  static Map<String, dynamic> getLastRead() => {
    'surahNumber': _prefs.getInt(_lastSurahNumberKey) ?? 1,
    'surahName': _prefs.getString(_lastSurahNameKey) ?? 'Al-Fatihah',
    'ayahNumber': _prefs.getInt(_lastAyahNumberKey) ?? 1,
    'pageNumber': _prefs.getInt(_lastPageNumberKey) ?? 1,
    'ayahText': _prefs.getString(_lastAyahTextKey) ?? '',
  };

  static Future<void> saveTheme(bool isDark) =>
      _prefs.setBool(_themeKey, isDark);

  static bool getTheme() => _prefs.getBool(_themeKey) ?? false;

  static Future<void> saveLanguage(String code) =>
      _prefs.setString(_languageKey, code);

  static String getLanguage() => _prefs.getString(_languageKey) ?? 'en';

  static Future<void> addBookmark(BookmarkModel bookmark) async {
    final saved = _prefs.getStringList(_bookmarksKey) ?? [];
    final exists = saved.any((item) {
      final decoded = jsonDecode(item);
      return decoded is Map<String, dynamic> &&
          BookmarkModel.fromJson(decoded).surahNumber == bookmark.surahNumber;
    });
    if (exists) return;
    saved.add(jsonEncode(bookmark.toJson()));
    await _prefs.setStringList(_bookmarksKey, saved);
  }

  static Future<void> removeBookmark(int surahNumber) async {
    final saved = _prefs.getStringList(_bookmarksKey) ?? [];
    saved.removeWhere((item) {
      final decoded = jsonDecode(item);
      return decoded is Map<String, dynamic> &&
          BookmarkModel.fromJson(decoded).surahNumber == surahNumber;
    });
    await _prefs.setStringList(_bookmarksKey, saved);
  }

  static Future<List<BookmarkModel>> getBookmarks() async {
    final saved = _prefs.getStringList(_bookmarksKey) ?? [];
    final result = <BookmarkModel>[];
    for (final item in saved) {
      final decoded = jsonDecode(item);
      if (decoded is Map<String, dynamic>) {
        result.add(BookmarkModel.fromJson(decoded));
      }
    }
    return result;
  }

  static Future<void> addAyahBookmark(AyahBookmarkModel bookmark) async {
    final saved = _prefs.getStringList(_ayahBookmarksKey) ?? [];
    saved.add(jsonEncode(bookmark.toJson()));
    await _prefs.setStringList(_ayahBookmarksKey, saved);
  }
}
