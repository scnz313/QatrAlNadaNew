import 'dart:convert';
import 'package:flutter/services.dart';

import '../core/utils/arabic_text_utils.dart';
import '../core/utils/book_content_parser.dart';
import 'book_catalog.dart';
import 'models/book_models.dart';

/// Offline repository loading, caching, and indexing Sharḥ Qaṭr al-Nadā from assets/data.json.
class BookRepository {
  List<BookChapter>? _cachedChapters;

  Future<List<BookChapter>> loadChapters() async {
    if (_cachedChapters != null) return _cachedChapters!;

    final rawJson = await rootBundle.loadString('assets/data.json');
    final decoded = json.decode(rawJson);
    if (decoded is! List) {
      throw const FormatException('صيغة ملف الكتاب غير صالحة.');
    }

    final chapters = <BookChapter>[];
    for (int i = 0; i < decoded.length; i++) {
      final entry = decoded[i];
      if (entry is! Map) continue;

      final id = (entry['id'] is int)
          ? entry['id'] as int
          : int.tryParse('${entry['id']}') ?? (i + 1);
      final rawTitle = entry['title']?.toString() ?? 'فصل ${i + 1}';
      final rawContent = entry['content']?.toString() ?? '';

      final paragraphs = BookContentParser.parseParagraphs(id, rawContent);
      final meta = BookCatalog.buildMeta(
        id: id,
        index: i,
        rawTitle: rawTitle,
        totalParagraphs: paragraphs.length,
      );

      final matnText = meta.matnParagraphCount > 0
          ? paragraphs.take(meta.matnParagraphCount).join(' ')
          : '';
      final sharhText = meta.matnParagraphCount > 0
          ? paragraphs.skip(meta.matnParagraphCount).join(' ')
          : paragraphs.join(' ');
      final fullText = paragraphs.join('\n');

      chapters.add(
        BookChapter(
          meta: meta,
          paragraphs: paragraphs,
          fullText: fullText,
          normalizedTitle: ArabicTextUtils.normalizeForSearch(meta.displayTitle),
          normalizedMatn: ArabicTextUtils.normalizeForSearch(matnText),
          normalizedSharh: ArabicTextUtils.normalizeForSearch(sharhText),
          normalizedFull: ArabicTextUtils.normalizeForSearch(fullText),
          wordCount: ArabicTextUtils.countWords(fullText),
        ),
      );
    }

    _cachedChapters = List.unmodifiable(chapters);
    return _cachedChapters!;
  }

  /// Diacritic-insensitive, hamza-normalized full-text search across the book.
  List<SearchResultItem> search({
    required List<BookChapter> chapters,
    required String query,
    required SearchScope scope,
  }) {
    final normQuery = ArabicTextUtils.normalizeForSearch(query).trim();
    if (normQuery.isEmpty) return const [];

    final tokens = normQuery
        .split(RegExp(r'\s+'))
        .where((t) => t.isNotEmpty)
        .toList();

    bool containsAllTokens(String haystack) {
      if (haystack.isEmpty) return false;
      if (haystack.contains(normQuery)) return true;
      return tokens.every(haystack.contains);
    }

    final results = <SearchResultItem>[];
    for (final chapter in chapters) {
      final inTitle = containsAllTokens(chapter.normalizedTitle);
      final inMatn = containsAllTokens(chapter.normalizedMatn);
      final inSharh = containsAllTokens(chapter.normalizedSharh);

      bool matches;
      switch (scope) {
        case SearchScope.all:
          matches = inTitle || inMatn || inSharh;
          break;
        case SearchScope.titles:
          matches = inTitle;
          break;
        case SearchScope.matn:
          matches = inMatn;
          break;
        case SearchScope.sharh:
          matches = inSharh;
          break;
      }

      if (!matches) continue;

      final countSource = scope == SearchScope.matn
          ? chapter.normalizedMatn
          : scope == SearchScope.sharh
              ? chapter.normalizedSharh
              : scope == SearchScope.titles
                  ? chapter.normalizedTitle
                  : chapter.normalizedFull;

      final exactCount = ArabicTextUtils.countOccurrences(countSource, normQuery);
      final fallbackCount = exactCount > 0
          ? exactCount
          : tokens.fold<int>(
              0,
              (sum, t) => sum + ArabicTextUtils.countOccurrences(countSource, t),
            );

      String snippetSource;
      if (scope == SearchScope.matn && chapter.matnParagraphs.isNotEmpty) {
        snippetSource = chapter.matnParagraphs.join(' ');
      } else if (scope == SearchScope.sharh && chapter.sharhParagraphs.isNotEmpty) {
        snippetSource = chapter.sharhParagraphs.join(' ');
      } else {
        snippetSource = chapter.paragraphs.join(' ');
      }

      final snippet = ArabicTextUtils.extractSnippet(
            snippetSource,
            normQuery,
            windowWordsBefore: 6,
            windowWordsAfter: 12,
          ) ??
          (chapter.paragraphs.isNotEmpty
              ? chapter.paragraphs.first.split(' ').take(18).join(' ')
              : '');

      results.add(
        SearchResultItem(
          chapter: chapter,
          matchCount: (inTitle ? 1 : 0) + fallbackCount,
          matchedTitle: inTitle,
          matchedInMatn: inMatn,
          matchedInSharh: inSharh,
          snippet: snippet,
        ),
      );
    }

    // Rank title hits first, then Matn hits, then higher frequency.
    results.sort((a, b) {
      if (a.matchedTitle != b.matchedTitle) {
        return a.matchedTitle ? -1 : 1;
      }
      if (a.matchedInMatn != b.matchedInMatn) {
        return a.matchedInMatn ? -1 : 1;
      }
      return b.matchCount.compareTo(a.matchCount);
    });

    return results;
  }
}
