import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

import 'models/book_models.dart';
import 'models/flashcard_models.dart';

/// Offline-only persistence backed by SharedPreferences (zero remote storage).
class LocalStorageService {
  static const _keySettings = 'qatr_v3_settings';
  static const _keyProgress = 'qatr_v3_progress';
  static const _keyBookmarks = 'qatr_v3_bookmarks';
  static const _keyHighlights = 'qatr_v3_highlights';
  static const _keyHistory = 'qatr_v3_history';
  static const _keyRecentSearches = 'qatr_v3_recent_searches';
  static const _keyFlashcardReviews = 'qatr_v3_flashcard_reviews';

  SharedPreferences? _prefs;

  Future<SharedPreferences> _instance() async {
    return _prefs ??= await SharedPreferences.getInstance();
  }

  Future<ReaderSettings> loadSettings() async {
    final prefs = await _instance();
    final raw = prefs.getString(_keySettings);
    if (raw == null || raw.isEmpty) return const ReaderSettings();
    try {
      return ReaderSettings.fromJson(json.decode(raw) as Map<String, dynamic>);
    } catch (_) {
      return const ReaderSettings();
    }
  }

  Future<void> saveSettings(ReaderSettings settings) async {
    final prefs = await _instance();
    await prefs.setString(_keySettings, json.encode(settings.toJson()));
  }

  Future<ReadingProgressState> loadProgress() async {
    final prefs = await _instance();
    final raw = prefs.getString(_keyProgress);
    if (raw == null || raw.isEmpty) return const ReadingProgressState();
    try {
      return ReadingProgressState.fromJson(
        json.decode(raw) as Map<String, dynamic>,
      );
    } catch (_) {
      return const ReadingProgressState();
    }
  }

  Future<void> saveProgress(ReadingProgressState progress) async {
    final prefs = await _instance();
    await prefs.setString(_keyProgress, json.encode(progress.toJson()));
  }

  Future<List<BookmarkEntry>> loadBookmarks() async {
    final prefs = await _instance();
    final raw = prefs.getString(_keyBookmarks);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final list = json.decode(raw) as List;
      return list
          .whereType<Map<String, dynamic>>()
          .map(BookmarkEntry.fromJson)
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> saveBookmarks(List<BookmarkEntry> items) async {
    final prefs = await _instance();
    await prefs.setString(
      _keyBookmarks,
      json.encode(items.map((e) => e.toJson()).toList()),
    );
  }

  Future<List<HighlightEntry>> loadHighlights() async {
    final prefs = await _instance();
    final raw = prefs.getString(_keyHighlights);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final list = json.decode(raw) as List;
      return list
          .whereType<Map<String, dynamic>>()
          .map(HighlightEntry.fromJson)
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> saveHighlights(List<HighlightEntry> items) async {
    final prefs = await _instance();
    await prefs.setString(
      _keyHighlights,
      json.encode(items.map((e) => e.toJson()).toList()),
    );
  }

  Future<List<ReadingHistoryEntry>> loadHistory() async {
    final prefs = await _instance();
    final raw = prefs.getString(_keyHistory);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final list = json.decode(raw) as List;
      return list
          .whereType<Map<String, dynamic>>()
          .map(ReadingHistoryEntry.fromJson)
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> saveHistory(List<ReadingHistoryEntry> items) async {
    final prefs = await _instance();
    await prefs.setString(
      _keyHistory,
      json.encode(items.map((e) => e.toJson()).toList()),
    );
  }

  Future<List<String>> loadRecentSearches() async {
    final prefs = await _instance();
    return prefs.getStringList(_keyRecentSearches) ?? const [];
  }

  Future<void> saveRecentSearches(List<String> items) async {
    final prefs = await _instance();
    await prefs.setStringList(_keyRecentSearches, items);
  }

  Future<Map<String, FlashcardReviewState>> loadFlashcardReviews() async {
    final prefs = await _instance();
    final raw = prefs.getString(_keyFlashcardReviews);
    if (raw == null || raw.isEmpty) return const {};
    try {
      final map = json.decode(raw) as Map<String, dynamic>;
      final out = <String, FlashcardReviewState>{};
      map.forEach((key, value) {
        if (value is Map<String, dynamic>) {
          out[key] = FlashcardReviewState.fromJson(value);
        }
      });
      return out;
    } catch (_) {
      return const {};
    }
  }

  Future<void> saveFlashcardReviews(
    Map<String, FlashcardReviewState> items,
  ) async {
    final prefs = await _instance();
    final encoded = items.map((k, v) => MapEntry(k, v.toJson()));
    await prefs.setString(_keyFlashcardReviews, json.encode(encoded));
  }
}
