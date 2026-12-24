import 'package:flutter/material.dart';

import '../../core/design/app_colors.dart';

/// Authentic major structural part (باب كبير / قسم) of Sharh Qatr al-Nada.
@immutable
class BookPart {
  final int number;
  final String title;
  final String subtitle;
  final int startChapterId; // 1-based inclusive
  final int endChapterId; // 1-based inclusive
  final IconData icon;

  const BookPart({
    required this.number,
    required this.title,
    required this.subtitle,
    required this.startChapterId,
    required this.endChapterId,
    required this.icon,
  });

  int get chapterCount => endChapterId - startChapterId + 1;

  bool containsId(int chapterId) =>
      chapterId >= startChapterId && chapterId <= endChapterId;
}

/// Editorial metadata for a single chapter in the 90-section Shamela digital edition.
@immutable
class ChapterMeta {
  final int id; // 1..90
  final int index; // 0..89
  final int partNumber;
  final String displayTitle;
  final String rawTitle;
  final int matnParagraphCount;
  final bool titleCorrected;

  const ChapterMeta({
    required this.id,
    required this.index,
    required this.partNumber,
    required this.displayTitle,
    required this.rawTitle,
    required this.matnParagraphCount,
    this.titleCorrected = false,
  });

  bool get hasMatnBlock => matnParagraphCount > 0;
}

/// Loaded and parsed chapter ready for display and fast normalized search.
@immutable
class BookChapter {
  final ChapterMeta meta;
  final List<String> paragraphs;
  final String fullText;
  final String normalizedTitle;
  final String normalizedMatn;
  final String normalizedSharh;
  final String normalizedFull;
  final int wordCount;

  const BookChapter({
    required this.meta,
    required this.paragraphs,
    required this.fullText,
    required this.normalizedTitle,
    required this.normalizedMatn,
    required this.normalizedSharh,
    required this.normalizedFull,
    required this.wordCount,
  });

  int get id => meta.id;
  int get index => meta.index;
  String get title => meta.displayTitle;

  List<String> get matnParagraphs => meta.matnParagraphCount <= 0
      ? const []
      : paragraphs.take(meta.matnParagraphCount).toList(growable: false);

  List<String> get sharhParagraphs => meta.matnParagraphCount <= 0
      ? paragraphs
      : paragraphs.skip(meta.matnParagraphCount).toList(growable: false);
}

@immutable
class BookmarkEntry {
  final int chapterIndex;
  final int? paragraphIndex;
  final String snippet;
  final String? note;
  final DateTime createdAt;

  const BookmarkEntry({
    required this.chapterIndex,
    this.paragraphIndex,
    required this.snippet,
    this.note,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'chapterIndex': chapterIndex,
        'paragraphIndex': paragraphIndex,
        'snippet': snippet,
        'note': note,
        'createdAt': createdAt.toIso8601String(),
      };

  factory BookmarkEntry.fromJson(Map<String, dynamic> json) => BookmarkEntry(
        chapterIndex: json['chapterIndex'] as int? ?? 0,
        paragraphIndex: json['paragraphIndex'] as int?,
        snippet: json['snippet'] as String? ?? '',
        note: json['note'] as String?,
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
            DateTime.now(),
      );
}

@immutable
class HighlightEntry {
  final String id;
  final int chapterIndex;
  final int paragraphIndex;
  final String text;
  final String colorToken; // 'amber' | 'sage' | 'rose'
  final String? note;
  final DateTime createdAt;

  const HighlightEntry({
    required this.id,
    required this.chapterIndex,
    required this.paragraphIndex,
    required this.text,
    required this.colorToken,
    this.note,
    required this.createdAt,
  });

  HighlightEntry copyWith({
    String? colorToken,
    String? note,
    bool clearNote = false,
  }) {
    return HighlightEntry(
      id: id,
      chapterIndex: chapterIndex,
      paragraphIndex: paragraphIndex,
      text: text,
      colorToken: colorToken ?? this.colorToken,
      note: clearNote ? null : (note ?? this.note),
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'chapterIndex': chapterIndex,
        'paragraphIndex': paragraphIndex,
        'text': text,
        'colorToken': colorToken,
        'note': note,
        'createdAt': createdAt.toIso8601String(),
      };

  factory HighlightEntry.fromJson(Map<String, dynamic> json) => HighlightEntry(
        id: json['id'] as String? ?? '${DateTime.now().microsecondsSinceEpoch}',
        chapterIndex: json['chapterIndex'] as int? ?? 0,
        paragraphIndex: json['paragraphIndex'] as int? ?? 0,
        text: json['text'] as String? ?? '',
        colorToken: json['colorToken'] as String? ?? 'amber',
        note: json['note'] as String?,
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
            DateTime.now(),
      );
}

@immutable
class ReadingHistoryEntry {
  final int chapterIndex;
  final double progress; // 0.0..1.0
  final DateTime visitedAt;

  const ReadingHistoryEntry({
    required this.chapterIndex,
    required this.progress,
    required this.visitedAt,
  });

  Map<String, dynamic> toJson() => {
        'chapterIndex': chapterIndex,
        'progress': progress,
        'visitedAt': visitedAt.toIso8601String(),
      };

  factory ReadingHistoryEntry.fromJson(Map<String, dynamic> json) =>
      ReadingHistoryEntry(
        chapterIndex: json['chapterIndex'] as int? ?? 0,
        progress: (json['progress'] as num?)?.toDouble() ?? 0.0,
        visitedAt: DateTime.tryParse(json['visitedAt'] as String? ?? '') ??
            DateTime.now(),
      );
}

/// Persisted reading & visual preferences.
@immutable
class ReaderSettings {
  final ReadingThemeMode themeMode;
  final String appLanguage; // 'ar' | 'en'
  final String fontFamily;
  final double fontSize;
  final double lineHeight;
  final double horizontalMargin;
  final bool justifyText;
  final bool showTashkeel;
  final bool highlightMatn;
  final bool matnOnlyMode;
  final bool showPaperTexture;
  final bool useArabicNumerals;
  final bool smartParagraphs;
  final bool focusRulerMode;
  final bool tapEdgesToTurn;
  final bool keepScreenAwake;
  final double readingBrightness; // 0.60..1.0

  const ReaderSettings({
    this.themeMode = ReadingThemeMode.dark,
    this.appLanguage = 'ar',
    this.fontFamily = 'Amiri',
    this.fontSize = 20.0,
    this.lineHeight = 1.95,
    this.horizontalMargin = 20.0,
    this.justifyText = false,
    this.showTashkeel = true,
    this.highlightMatn = true,
    this.matnOnlyMode = false,
    this.showPaperTexture = false,
    this.useArabicNumerals = true,
    this.smartParagraphs = true,
    this.focusRulerMode = false,
    this.tapEdgesToTurn = true,
    this.keepScreenAwake = false,
    this.readingBrightness = 1.0,
  });

  ReaderSettings copyWith({
    ReadingThemeMode? themeMode,
    String? appLanguage,
    String? fontFamily,
    double? fontSize,
    double? lineHeight,
    double? horizontalMargin,
    bool? justifyText,
    bool? showTashkeel,
    bool? highlightMatn,
    bool? matnOnlyMode,
    bool? showPaperTexture,
    bool? useArabicNumerals,
    bool? smartParagraphs,
    bool? focusRulerMode,
    bool? tapEdgesToTurn,
    bool? keepScreenAwake,
    double? readingBrightness,
  }) {
    return ReaderSettings(
      themeMode: themeMode ?? this.themeMode,
      appLanguage: appLanguage ?? this.appLanguage,
      fontFamily: fontFamily ?? this.fontFamily,
      fontSize: fontSize ?? this.fontSize,
      lineHeight: lineHeight ?? this.lineHeight,
      horizontalMargin: horizontalMargin ?? this.horizontalMargin,
      justifyText: justifyText ?? this.justifyText,
      showTashkeel: showTashkeel ?? this.showTashkeel,
      highlightMatn: highlightMatn ?? this.highlightMatn,
      matnOnlyMode: matnOnlyMode ?? this.matnOnlyMode,
      showPaperTexture: showPaperTexture ?? this.showPaperTexture,
      useArabicNumerals: useArabicNumerals ?? this.useArabicNumerals,
      smartParagraphs: smartParagraphs ?? this.smartParagraphs,
      focusRulerMode: focusRulerMode ?? this.focusRulerMode,
      tapEdgesToTurn: tapEdgesToTurn ?? this.tapEdgesToTurn,
      keepScreenAwake: keepScreenAwake ?? this.keepScreenAwake,
      readingBrightness: readingBrightness ?? this.readingBrightness,
    );
  }

  Map<String, dynamic> toJson() => {
        'themeMode': themeMode.id,
        'appLanguage': appLanguage,
        'fontFamily': fontFamily,
        'fontSize': fontSize,
        'lineHeight': lineHeight,
        'horizontalMargin': horizontalMargin,
        'justifyText': justifyText,
        'showTashkeel': showTashkeel,
        'highlightMatn': highlightMatn,
        'matnOnlyMode': matnOnlyMode,
        'showPaperTexture': showPaperTexture,
        'useArabicNumerals': useArabicNumerals,
        'smartParagraphs': smartParagraphs,
        'focusRulerMode': focusRulerMode,
        'tapEdgesToTurn': tapEdgesToTurn,
        'keepScreenAwake': keepScreenAwake,
        'readingBrightness': readingBrightness,
      };

  factory ReaderSettings.fromJson(Map<String, dynamic> json) {
    final lang = (json['appLanguage'] as String?) == 'en' ? 'en' : 'ar';
    return ReaderSettings(
      themeMode: ReadingThemeModeMeta.fromId(json['themeMode'] as String?),
      appLanguage: lang,
      fontFamily: json['fontFamily'] as String? ?? 'Amiri',
      fontSize:
          ((json['fontSize'] as num?)?.toDouble() ?? 20.0).clamp(15.0, 34.0),
      lineHeight:
          ((json['lineHeight'] as num?)?.toDouble() ?? 1.95).clamp(1.45, 2.5),
      horizontalMargin: ((json['horizontalMargin'] as num?)?.toDouble() ?? 20.0)
          .clamp(12.0, 40.0),
      justifyText: json['justifyText'] as bool? ?? false,
      showTashkeel: json['showTashkeel'] as bool? ?? true,
      highlightMatn: json['highlightMatn'] as bool? ?? true,
      matnOnlyMode: json['matnOnlyMode'] as bool? ?? false,
      showPaperTexture: json['showPaperTexture'] as bool? ?? false,
      useArabicNumerals: json['useArabicNumerals'] as bool? ?? (lang == 'ar'),
      smartParagraphs: json['smartParagraphs'] as bool? ?? true,
      focusRulerMode: json['focusRulerMode'] as bool? ?? false,
      tapEdgesToTurn: json['tapEdgesToTurn'] as bool? ?? true,
      keepScreenAwake: json['keepScreenAwake'] as bool? ?? false,
      readingBrightness: ((json['readingBrightness'] as num?)?.toDouble() ?? 1.0)
          .clamp(0.60, 1.0),
    );
  }
}

/// Overall reading position & completion tracking state.
@immutable
class ReadingProgressState {
  final int lastChapterIndex;
  final double lastScrollOffset;
  final double lastChapterFraction;
  final Set<int> completedChapters;
  final Map<int, double> chapterOffsets;

  const ReadingProgressState({
    this.lastChapterIndex = 0,
    this.lastScrollOffset = 0.0,
    this.lastChapterFraction = 0.0,
    this.completedChapters = const {},
    this.chapterOffsets = const {},
  });

  ReadingProgressState copyWith({
    int? lastChapterIndex,
    double? lastScrollOffset,
    double? lastChapterFraction,
    Set<int>? completedChapters,
    Map<int, double>? chapterOffsets,
  }) {
    return ReadingProgressState(
      lastChapterIndex: lastChapterIndex ?? this.lastChapterIndex,
      lastScrollOffset: lastScrollOffset ?? this.lastScrollOffset,
      lastChapterFraction: lastChapterFraction ?? this.lastChapterFraction,
      completedChapters: completedChapters ?? this.completedChapters,
      chapterOffsets: chapterOffsets ?? this.chapterOffsets,
    );
  }

  Map<String, dynamic> toJson() => {
        'lastChapterIndex': lastChapterIndex,
        'lastScrollOffset': lastScrollOffset,
        'lastChapterFraction': lastChapterFraction,
        'completedChapters': completedChapters.toList(),
        'chapterOffsets': chapterOffsets.map((k, v) => MapEntry('$k', v)),
      };

  factory ReadingProgressState.fromJson(Map<String, dynamic> json) {
    final completedRaw = (json['completedChapters'] as List?) ?? const [];
    final offsetsRaw = (json['chapterOffsets'] as Map?) ?? const {};
    return ReadingProgressState(
      lastChapterIndex: json['lastChapterIndex'] as int? ?? 0,
      lastScrollOffset: (json['lastScrollOffset'] as num?)?.toDouble() ?? 0.0,
      lastChapterFraction:
          (json['lastChapterFraction'] as num?)?.toDouble() ?? 0.0,
      completedChapters: completedRaw.whereType<int>().toSet(),
      chapterOffsets: offsetsRaw.map(
        (k, v) => MapEntry(int.tryParse('$k') ?? 0, (v as num?)?.toDouble() ?? 0.0),
      ),
    );
  }
}

/// Filter scope for smart Arabic search.
enum SearchScope { all, titles, matn, sharh }

extension SearchScopeLabel on SearchScope {
  String get labelAr {
    switch (this) {
      case SearchScope.all:
        return 'الكل';
      case SearchScope.titles:
        return 'العناوين';
      case SearchScope.matn:
        return 'المتن';
      case SearchScope.sharh:
        return 'الشرح';
    }
  }
}

@immutable
class SearchResultItem {
  final BookChapter chapter;
  final int matchCount;
  final bool matchedTitle;
  final bool matchedInMatn;
  final bool matchedInSharh;
  final String snippet;

  const SearchResultItem({
    required this.chapter,
    required this.matchCount,
    required this.matchedTitle,
    required this.matchedInMatn,
    required this.matchedInSharh,
    required this.snippet,
  });
}
