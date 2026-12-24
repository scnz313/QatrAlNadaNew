import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/design/app_colors.dart';
import '../core/l10n/app_strings.dart';
import '../data/book_repository.dart';
import '../data/local_storage_service.dart';
import '../data/models/book_models.dart';

final bookRepositoryProvider = Provider<BookRepository>((ref) {
  return BookRepository();
});

final localStorageProvider = Provider<LocalStorageService>((ref) {
  return LocalStorageService();
});

final chaptersProvider = FutureProvider<List<BookChapter>>((ref) async {
  return ref.read(bookRepositoryProvider).loadChapters();
});

/// Persistent reader settings notifier.
class ReaderSettingsNotifier extends StateNotifier<ReaderSettings> {
  final LocalStorageService _storage;

  ReaderSettingsNotifier(this._storage) : super(const ReaderSettings()) {
    _hydrate();
  }

  Future<void> _hydrate() async {
    final loaded = await _storage.loadSettings();
    if (mounted) state = loaded;
  }

  void _update(ReaderSettings next) {
    state = next;
    _storage.saveSettings(next);
  }

  void setThemeMode(ReadingThemeMode mode) =>
      _update(state.copyWith(themeMode: mode));

  void setAppLanguage(AppLanguage lang) => _update(
        state.copyWith(
          appLanguage: lang.code,
          useArabicNumerals: lang.isArabic,
        ),
      );

  void setFontFamily(String family) =>
      _update(state.copyWith(fontFamily: family));

  void setFontSize(double size) =>
      _update(state.copyWith(fontSize: size.clamp(15.0, 34.0)));

  void increaseFontSize() => setFontSize(state.fontSize + 1.5);

  void decreaseFontSize() => setFontSize(state.fontSize - 1.5);

  void setLineHeight(double height) =>
      _update(state.copyWith(lineHeight: height.clamp(1.45, 2.5)));

  void setHorizontalMargin(double margin) =>
      _update(state.copyWith(horizontalMargin: margin.clamp(12.0, 40.0)));

  void toggleJustifyText() =>
      _update(state.copyWith(justifyText: !state.justifyText));

  void toggleTashkeel() =>
      _update(state.copyWith(showTashkeel: !state.showTashkeel));

  void toggleHighlightMatn() =>
      _update(state.copyWith(highlightMatn: !state.highlightMatn));

  void toggleMatnOnlyMode() =>
      _update(state.copyWith(matnOnlyMode: !state.matnOnlyMode));

  void setMatnOnlyMode(bool enabled) {
    if (state.matnOnlyMode != enabled) {
      _update(state.copyWith(matnOnlyMode: enabled));
    }
  }

  void togglePaperTexture() =>
      _update(state.copyWith(showPaperTexture: !state.showPaperTexture));

  void toggleArabicNumerals() =>
      _update(state.copyWith(useArabicNumerals: !state.useArabicNumerals));

  void toggleSmartParagraphs() =>
      _update(state.copyWith(smartParagraphs: !state.smartParagraphs));

  void toggleFocusRulerMode() =>
      _update(state.copyWith(focusRulerMode: !state.focusRulerMode));

  void toggleTapEdgesToTurn() =>
      _update(state.copyWith(tapEdgesToTurn: !state.tapEdgesToTurn));

  void toggleKeepScreenAwake() =>
      _update(state.copyWith(keepScreenAwake: !state.keepScreenAwake));

  void setReadingBrightness(double value) =>
      _update(state.copyWith(readingBrightness: value.clamp(0.60, 1.0)));

  void resetTypography() => _update(
        state.copyWith(
          fontFamily: 'Amiri',
          fontSize: 20.0,
          lineHeight: 1.95,
          horizontalMargin: 20.0,
          justifyText: false,
          showTashkeel: true,
          highlightMatn: true,
          matnOnlyMode: false,
          showPaperTexture: false,
          smartParagraphs: true,
          focusRulerMode: false,
          tapEdgesToTurn: true,
          readingBrightness: 1.0,
        ),
      );
}

final readerSettingsProvider =
    StateNotifierProvider<ReaderSettingsNotifier, ReaderSettings>((ref) {
  return ReaderSettingsNotifier(ref.read(localStorageProvider));
});

final appLanguageProvider = Provider<AppLanguage>((ref) {
  final code = ref.watch(readerSettingsProvider.select((s) => s.appLanguage));
  return AppLanguage.fromCode(code);
});

final appStringsProvider = Provider<AppStrings>((ref) {
  return AppStrings.of(ref.watch(appLanguageProvider));
});

/// Persistent reading progress & completion notifier.
class ReadingProgressNotifier extends StateNotifier<ReadingProgressState> {
  final LocalStorageService _storage;

  ReadingProgressNotifier(this._storage) : super(const ReadingProgressState()) {
    _hydrate();
  }

  Future<void> _hydrate() async {
    final loaded = await _storage.loadProgress();
    if (mounted) state = loaded;
  }

  void recordPosition({
    required int chapterIndex,
    required double offset,
    required double fraction,
  }) {
    final clampedFraction = fraction.clamp(0.0, 1.0);
    final offsets = Map<int, double>.from(state.chapterOffsets);
    offsets[chapterIndex] = offset;

    final completed = Set<int>.from(state.completedChapters);
    if (clampedFraction >= 0.88) {
      completed.add(chapterIndex);
    }

    state = state.copyWith(
      lastChapterIndex: chapterIndex,
      lastScrollOffset: offset,
      lastChapterFraction: clampedFraction,
      chapterOffsets: offsets,
      completedChapters: completed,
    );
    _storage.saveProgress(state);
  }

  void toggleChapterCompleted(int chapterIndex) {
    final completed = Set<int>.from(state.completedChapters);
    if (completed.contains(chapterIndex)) {
      completed.remove(chapterIndex);
    } else {
      completed.add(chapterIndex);
    }
    state = state.copyWith(completedChapters: completed);
    _storage.saveProgress(state);
  }

  void resetProgress() {
    state = const ReadingProgressState();
    _storage.saveProgress(state);
  }
}

final readingProgressProvider =
    StateNotifierProvider<ReadingProgressNotifier, ReadingProgressState>((ref) {
  return ReadingProgressNotifier(ref.read(localStorageProvider));
});

/// Persistent bookmarks notifier.
class BookmarksNotifier extends StateNotifier<List<BookmarkEntry>> {
  final LocalStorageService _storage;

  BookmarksNotifier(this._storage) : super(const []) {
    _hydrate();
  }

  Future<void> _hydrate() async {
    final loaded = await _storage.loadBookmarks();
    if (mounted) state = loaded;
  }

  bool isChapterBookmarked(int chapterIndex) {
    return state.any((b) => b.chapterIndex == chapterIndex);
  }

  void toggleBookmark({
    required int chapterIndex,
    required String snippet,
    int? paragraphIndex,
    String? note,
  }) {
    final existingIdx =
        state.indexWhere((b) => b.chapterIndex == chapterIndex);
    final next = List<BookmarkEntry>.from(state);
    if (existingIdx >= 0) {
      next.removeAt(existingIdx);
    } else {
      next.insert(
        0,
        BookmarkEntry(
          chapterIndex: chapterIndex,
          paragraphIndex: paragraphIndex,
          snippet: snippet,
          note: note,
          createdAt: DateTime.now(),
        ),
      );
    }
    state = next;
    _storage.saveBookmarks(next);
  }

  void restoreBookmark(BookmarkEntry entry) {
    final next = List<BookmarkEntry>.from(state);
    next.removeWhere((b) => b.chapterIndex == entry.chapterIndex);
    next.insert(0, entry);
    state = next;
    _storage.saveBookmarks(next);
  }

  void removeAt(int chapterIndex) {
    final next = state.where((b) => b.chapterIndex != chapterIndex).toList();
    state = next;
    _storage.saveBookmarks(next);
  }

  void clearAll() {
    state = const [];
    _storage.saveBookmarks(state);
  }
}

final bookmarksProvider =
    StateNotifierProvider<BookmarksNotifier, List<BookmarkEntry>>((ref) {
  return BookmarksNotifier(ref.read(localStorageProvider));
});

/// Persistent highlights and personal grammatical notes notifier.
class HighlightsNotifier extends StateNotifier<List<HighlightEntry>> {
  final LocalStorageService _storage;

  HighlightsNotifier(this._storage) : super(const []) {
    _hydrate();
  }

  Future<void> _hydrate() async {
    final loaded = await _storage.loadHighlights();
    if (mounted) state = loaded;
  }

  void saveHighlight({
    required int chapterIndex,
    required int paragraphIndex,
    required String text,
    required String colorToken,
    String? note,
  }) {
    final trimmed = note?.trim();
    final hasNote = trimmed != null && trimmed.isNotEmpty;
    final next = List<HighlightEntry>.from(state);
    final existing = next.indexWhere(
      (h) =>
          h.chapterIndex == chapterIndex && h.paragraphIndex == paragraphIndex,
    );
    if (existing >= 0) {
      next[existing] = next[existing].copyWith(
        colorToken: colorToken,
        note: hasNote ? trimmed : null,
        clearNote: !hasNote,
      );
    } else {
      next.insert(
        0,
        HighlightEntry(
          id: '${chapterIndex}_${paragraphIndex}_${DateTime.now().millisecondsSinceEpoch}',
          chapterIndex: chapterIndex,
          paragraphIndex: paragraphIndex,
          text: text,
          colorToken: colorToken,
          note: hasNote ? trimmed : null,
          createdAt: DateTime.now(),
        ),
      );
    }
    state = next;
    _storage.saveHighlights(next);
  }

  void deleteById(String id) {
    final next = state.where((h) => h.id != id).toList();
    state = next;
    _storage.saveHighlights(next);
  }

  HighlightEntry? findForParagraph(int chapterIndex, int paragraphIndex) {
    for (final h in state) {
      if (h.chapterIndex == chapterIndex &&
          h.paragraphIndex == paragraphIndex) {
        return h;
      }
    }
    return null;
  }

  void clearAll() {
    state = const [];
    _storage.saveHighlights(state);
  }
}

final highlightsProvider =
    StateNotifierProvider<HighlightsNotifier, List<HighlightEntry>>((ref) {
  return HighlightsNotifier(ref.read(localStorageProvider));
});

/// Persistent recently-read chapter history notifier.
class ReadingHistoryNotifier extends StateNotifier<List<ReadingHistoryEntry>> {
  final LocalStorageService _storage;

  ReadingHistoryNotifier(this._storage) : super(const []) {
    _hydrate();
  }

  Future<void> _hydrate() async {
    final loaded = await _storage.loadHistory();
    if (mounted) state = loaded;
  }

  void recordVisit(int chapterIndex, {double progress = 0.0}) {
    final next = List<ReadingHistoryEntry>.from(state);
    final existingIdx = next.indexWhere((e) => e.chapterIndex == chapterIndex);
    double bestProgress = progress;
    if (existingIdx >= 0) {
      if (next[existingIdx].progress > bestProgress) {
        bestProgress = next[existingIdx].progress;
      }
      next.removeAt(existingIdx);
    }
    next.insert(
      0,
      ReadingHistoryEntry(
        chapterIndex: chapterIndex,
        progress: bestProgress.clamp(0.0, 1.0),
        visitedAt: DateTime.now(),
      ),
    );
    if (next.length > 30) {
      next.removeRange(30, next.length);
    }
    state = next;
    _storage.saveHistory(next);
  }

  void clear() {
    state = const [];
    _storage.saveHistory(state);
  }
}

final readingHistoryProvider =
    StateNotifierProvider<ReadingHistoryNotifier, List<ReadingHistoryEntry>>(
        (ref) {
  return ReadingHistoryNotifier(ref.read(localStorageProvider));
});

/// Persistent recent search terms notifier.
class RecentSearchesNotifier extends StateNotifier<List<String>> {
  final LocalStorageService _storage;

  RecentSearchesNotifier(this._storage) : super(const []) {
    _hydrate();
  }

  Future<void> _hydrate() async {
    final loaded = await _storage.loadRecentSearches();
    if (mounted) state = loaded;
  }

  void addQuery(String query) {
    final trimmed = query.trim();
    if (trimmed.length < 2) return;
    final next = List<String>.from(state);
    next.remove(trimmed);
    next.insert(0, trimmed);
    if (next.length > 8) next.removeRange(8, next.length);
    state = next;
    _storage.saveRecentSearches(next);
  }

  void removeQuery(String query) {
    final next = state.where((q) => q != query).toList();
    state = next;
    _storage.saveRecentSearches(next);
  }

  void clear() {
    state = const [];
    _storage.saveRecentSearches(state);
  }
}

final recentSearchesProvider =
    StateNotifierProvider<RecentSearchesNotifier, List<String>>((ref) {
  return RecentSearchesNotifier(ref.read(localStorageProvider));
});
