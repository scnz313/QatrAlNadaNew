import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/design/app_colors.dart';
import '../core/l10n/app_strings.dart';
import '../data/book_repository.dart';
import '../data/local_storage_service.dart';
import '../data/models/book_models.dart';
import '../data/models/flashcard_models.dart';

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

  void setEnglishReadingMode(EnglishReadingMode mode) =>
      _update(state.copyWith(englishReadingMode: mode));

  void toggleTapWordLookup() =>
      _update(state.copyWith(tapWordLookup: !state.tapWordLookup));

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
    final existingIdx = state.indexWhere((b) => b.chapterIndex == chapterIndex);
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

/// Persistent highlights and personal grammatical notes notifier (v2: supports
/// multiple exact-span highlights per paragraph, standalone chapter notes, tags,
/// undo restore, and Markdown/JSON export-import).
class HighlightsNotifier extends StateNotifier<List<HighlightEntry>> {
  final LocalStorageService _storage;

  HighlightsNotifier(this._storage) : super(const []) {
    _hydrate();
  }

  Future<void> _hydrate() async {
    final loaded = await _storage.loadHighlights();
    if (mounted) state = loaded;
  }

  void _commit(List<HighlightEntry> next) {
    state = next;
    _storage.saveHighlights(next);
  }

  HighlightEntry saveHighlight({
    String? id,
    required int chapterIndex,
    required int paragraphIndex,
    int? startOffset,
    int? endOffset,
    required String text,
    required String colorToken,
    String? title,
    String? note,
    List<String> tags = const [],
    bool isStandalone = false,
  }) {
    final trimmedNote = note?.trim();
    final hasNote = trimmedNote != null && trimmedNote.isNotEmpty;
    final trimmedTitle = title?.trim();
    final hasTitle = trimmedTitle != null && trimmedTitle.isNotEmpty;
    final now = DateTime.now();
    final next = List<HighlightEntry>.from(state);

    if (id != null && id.isNotEmpty) {
      final existingIdx = next.indexWhere((h) => h.id == id);
      if (existingIdx >= 0) {
        final updated = next[existingIdx].copyWith(
          paragraphIndex: paragraphIndex,
          startOffset: startOffset,
          endOffset: endOffset,
          clearSpan: startOffset == null || endOffset == null,
          text: text,
          colorToken: colorToken,
          title: hasTitle ? trimmedTitle : null,
          clearTitle: !hasTitle,
          note: hasNote ? trimmedNote : null,
          clearNote: !hasNote,
          tags: tags,
          isStandalone: isStandalone,
          updatedAt: now,
        );
        next[existingIdx] = updated;
        _commit(next);
        return updated;
      }
    }

    final created = HighlightEntry(
      id: id ??
          '${chapterIndex}_${paragraphIndex}_${now.microsecondsSinceEpoch}',
      chapterIndex: chapterIndex,
      paragraphIndex: paragraphIndex,
      startOffset: startOffset,
      endOffset: endOffset,
      text: text,
      colorToken: colorToken,
      title: hasTitle ? trimmedTitle : null,
      note: hasNote ? trimmedNote : null,
      tags: tags,
      isStandalone: isStandalone,
      createdAt: now,
      updatedAt: now,
    );
    next.insert(0, created);
    _commit(next);
    return created;
  }

  void restoreEntry(HighlightEntry entry, {int? atIndex}) {
    final next = List<HighlightEntry>.from(state)
      ..removeWhere((h) => h.id == entry.id);
    final idx = (atIndex ?? 0).clamp(0, next.length);
    next.insert(idx, entry);
    _commit(next);
  }

  void deleteById(String id) {
    final next = state.where((h) => h.id != id).toList();
    _commit(next);
  }

  List<HighlightEntry> forParagraph(int chapterIndex, int paragraphIndex) {
    return state
        .where(
          (h) =>
              !h.isStandalone &&
              h.chapterIndex == chapterIndex &&
              h.paragraphIndex == paragraphIndex,
        )
        .toList(growable: false);
  }

  List<HighlightEntry> standaloneForChapter(int chapterIndex) {
    return state
        .where((h) => h.isStandalone && h.chapterIndex == chapterIndex)
        .toList(growable: false);
  }

  HighlightEntry? findById(String id) {
    for (final h in state) {
      if (h.id == id) return h;
    }
    return null;
  }

  String exportAsJson() {
    final payload = {
      'app': 'qatar_al_nada',
      'schemaVersion': 2,
      'exportedAt': DateTime.now().toIso8601String(),
      'entries': state.map((e) => e.toJson()).toList(),
    };
    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  String exportAsMarkdown(List<BookChapter> chapters, AppStrings t) {
    final buf = StringBuffer();
    buf.writeln('# ${t.appTitle} — ${t.highlightsTitle}');
    buf.writeln();
    final sorted = List<HighlightEntry>.from(state)
      ..sort((a, b) {
        final cmp = a.chapterIndex.compareTo(b.chapterIndex);
        if (cmp != 0) return cmp;
        final ap = a.isStandalone ? -1 : a.paragraphIndex;
        final bp = b.isStandalone ? -1 : b.paragraphIndex;
        if (ap != bp) return ap.compareTo(bp);
        return (a.startOffset ?? 0).compareTo(b.startOffset ?? 0);
      });
    int? currentCh;
    for (final h in sorted) {
      final ch = (h.chapterIndex >= 0 && h.chapterIndex < chapters.length)
          ? chapters[h.chapterIndex]
          : null;
      if (currentCh != h.chapterIndex) {
        currentCh = h.chapterIndex;
        final title = ch != null
            ? '${ch.id}. ${ch.title}'
            : t.chapterLabel(h.chapterIndex + 1, useArabicIndic: false);
        buf.writeln('## $title');
        buf.writeln();
      }
      if (h.isStandalone) {
        buf.writeln(
            '### ${h.title?.isNotEmpty == true ? h.title : t.standaloneNoteLabel}');
      } else {
        buf.writeln('> ${h.text.trim()}');
      }
      if (h.hasNote) {
        buf.writeln();
        buf.writeln(h.note!.trim());
      }
      if (h.tags.isNotEmpty) {
        buf.writeln();
        buf.writeln(
            'Tags: ${h.tags.map((tag) => '#${t.noteTagLabel(tag)}').join(' ')}');
      }
      buf.writeln();
      buf.writeln('---');
      buf.writeln();
    }
    return buf.toString().trimRight();
  }

  /// Parses and imports a JSON backup exported by [exportAsJson] or raw list.
  /// Returns the number of added/updated entries, or throws [FormatException].
  int importFromJson(String rawJson, {bool merge = true}) {
    final decoded = json.decode(rawJson);
    final rawList = decoded is List
        ? decoded
        : (decoded is Map<String, dynamic> && decoded['entries'] is List)
            ? decoded['entries'] as List
            : throw const FormatException('Invalid notes backup format');
    final incoming = <HighlightEntry>[];
    for (final item in rawList) {
      if (item is Map<String, dynamic>) {
        incoming.add(HighlightEntry.fromJson(item));
      }
    }
    if (!merge) {
      _commit(incoming);
      return incoming.length;
    }
    final byId = <String, HighlightEntry>{for (final h in state) h.id: h};
    var count = 0;
    for (final h in incoming) {
      byId[h.id] = h;
      count++;
    }
    final merged = byId.values.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    _commit(merged);
    return count;
  }

  void clearAll() {
    _commit(const []);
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

/// Persistent SM-2 spaced-repetition state keyed by flashcard ID (`g_*` / `h_*`).
class FlashcardReviewsNotifier
    extends StateNotifier<Map<String, FlashcardReviewState>> {
  final LocalStorageService _storage;

  FlashcardReviewsNotifier(this._storage) : super(const {}) {
    _hydrate();
  }

  Future<void> _hydrate() async {
    final loaded = await _storage.loadFlashcardReviews();
    if (mounted) state = loaded;
  }

  FlashcardReviewState grade(
    String cardId,
    ReviewQuality quality, {
    DateTime? now,
  }) {
    final current = state[cardId] ?? const FlashcardReviewState();
    final updated = current.schedule(quality, now: now);
    final next = Map<String, FlashcardReviewState>.from(state);
    next[cardId] = updated;
    state = next;
    _storage.saveFlashcardReviews(next);
    return updated;
  }

  void resetAll() {
    state = const {};
    _storage.saveFlashcardReviews(state);
  }
}

final flashcardReviewsProvider = StateNotifierProvider<FlashcardReviewsNotifier,
    Map<String, FlashcardReviewState>>((ref) {
  return FlashcardReviewsNotifier(ref.read(localStorageProvider));
});
