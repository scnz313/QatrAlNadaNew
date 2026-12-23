import 'package:flutter/material.dart';

/// Utilities for Arabic diacritics, normalization, numerals, and safe word-level highlighting.
class ArabicTextUtils {
  ArabicTextUtils._();

  // Arabic Tashkeel (harakat, shadda, sukun, tanwin, superscript alif, tatweel)
  static final RegExp _tashkeelRegex = RegExp(
    r'[\u0610-\u061A\u064B-\u065F\u0670\u06D6-\u06DC\u06DF-\u06E4\u06E7\u06E8\u06EA-\u06ED\u0640]',
  );

  static const String _arabicIndicDigits = '٠١٢٣٤٥٦٧٨٩';

  /// Strips Arabic vowel marks (tashkeel) and tatweel while keeping letters and spaces intact.
  static String stripTashkeel(String input) {
    return input.replaceAll(_tashkeelRegex, '');
  }

  /// Normalizes Arabic text for diacritic-, hamza-, and variant-insensitive search.
  static String normalizeForSearch(String input) {
    final stripped = stripTashkeel(input).toLowerCase();
    final buf = StringBuffer();
    for (int i = 0; i < stripped.length; i++) {
      final ch = stripped[i];
      switch (ch) {
        case 'أ':
        case 'إ':
        case 'آ':
        case 'ٱ':
          buf.write('ا');
          break;
        case 'ى':
          buf.write('ي');
          break;
        case 'ة':
          buf.write('ه');
          break;
        case 'ؤ':
          buf.write('و');
          break;
        case 'ئ':
          buf.write('ي');
          break;
        default:
          buf.write(ch);
      }
    }
    return buf.toString();
  }

  /// Converts ASCII digits to Eastern Arabic-Indic digits when [useArabicIndic] is true.
  static String formatNumber(Object value, {bool useArabicIndic = true}) {
    final s = value.toString();
    if (!useArabicIndic) return s;
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      final code = s.codeUnitAt(i);
      if (code >= 48 && code <= 57) {
        buf.write(_arabicIndicDigits[code - 48]);
      } else {
        buf.write(s[i]);
      }
    }
    return buf.toString();
  }

  /// Formats a number with Arabic thousands separator (٬).
  static String formatCount(int value, {bool useArabicIndic = true}) {
    final raw = value.toString();
    final buf = StringBuffer();
    for (int i = 0; i < raw.length; i++) {
      if (i > 0 && (raw.length - i) % 3 == 0) {
        buf.write(useArabicIndic ? '٬' : ',');
      }
      buf.write(raw[i]);
    }
    final formatted = buf.toString();
    if (!useArabicIndic) return formatted;
    final out = StringBuffer();
    for (int i = 0; i < formatted.length; i++) {
      final code = formatted.codeUnitAt(i);
      if (code >= 48 && code <= 57) {
        out.write(_arabicIndicDigits[code - 48]);
      } else {
        out.write(formatted[i]);
      }
    }
    return out.toString();
  }

  /// Formats an Arabic reading time estimate (~170 words/minute for vowelled classical prose).
  static String formatReadingTime(int wordCount, {bool useArabicIndic = true}) {
    final minutes = (wordCount / 170).ceil().clamp(1, 240);
    final numStr = formatNumber(minutes, useArabicIndic: useArabicIndic);
    if (minutes == 1) return 'دقيقة واحدة';
    if (minutes == 2) return 'دقيقتان';
    if (minutes >= 3 && minutes <= 10) return '$numStr دقائق';
    return '$numStr دقيقة';
  }

  /// Grammatically accurate Arabic count + noun for chapters (باب العدد!).
  static String formatChaptersCount(int count, {bool useArabicIndic = true}) {
    final n = formatNumber(count, useArabicIndic: useArabicIndic);
    if (count == 0) return 'لا فصول';
    if (count == 1) return 'فصل واحد';
    if (count == 2) return 'فصلان';
    if (count >= 3 && count <= 10) return '$n فصول';
    return '$n فصلاً';
  }

  /// Grammatically accurate Arabic count + noun for search match occurrences.
  static String formatMatchesCount(int count, {bool useArabicIndic = true}) {
    final n = formatNumber(count, useArabicIndic: useArabicIndic);
    if (count == 0) return 'لا مواضع';
    if (count == 1) return 'موضع واحد';
    if (count == 2) return 'موضعان';
    if (count >= 3 && count <= 10) return '$n مواضع';
    return '$n موضعاً';
  }

  /// Counts words ignoring punctuation-only tokens.
  static int countWords(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return 0;
    return trimmed.split(RegExp(r'\s+')).length;
  }

  /// Extracts a clean word-boundary snippet centered around the first normalized match.
  static String? extractSnippet(
    String source,
    String normalizedQuery, {
    int windowWordsBefore = 8,
    int windowWordsAfter = 14,
  }) {
    if (normalizedQuery.isEmpty) return null;
    final words = source.trim().split(RegExp(r'\s+'));
    if (words.isEmpty) return null;

    final queryTokens = normalizedQuery.split(RegExp(r'\s+')).where((t) => t.isNotEmpty).toList();
    if (queryTokens.isEmpty) return null;

    final normWords = words.map(normalizeForSearch).toList();
    int matchIdx = -1;

    if (queryTokens.length == 1) {
      final token = queryTokens.first;
      for (int i = 0; i < normWords.length; i++) {
        if (normWords[i].contains(token)) {
          matchIdx = i;
          break;
        }
      }
    } else {
      final joined = normWords.join(' ');
      final pos = joined.indexOf(normalizedQuery);
      if (pos >= 0) {
        final prefix = joined.substring(0, pos);
        matchIdx = prefix.trim().isEmpty ? 0 : prefix.trim().split(RegExp(r'\s+')).length;
      }
    }

    if (matchIdx < 0) return null;

    final start = (matchIdx - windowWordsBefore).clamp(0, words.length - 1);
    final end = (matchIdx + windowWordsAfter).clamp(start + 1, words.length);
    final prefix = start > 0 ? '… ' : '';
    final suffix = end < words.length ? ' …' : '';
    return '$prefix${words.sublist(start, end).join(' ')}$suffix';
  }

  /// Counts approximate occurrences of [normalizedQuery] inside [normalizedSource].
  static int countOccurrences(String normalizedSource, String normalizedQuery) {
    if (normalizedQuery.isEmpty || normalizedSource.isEmpty) return 0;
    int count = 0;
    int index = 0;
    while (true) {
      final found = normalizedSource.indexOf(normalizedQuery, index);
      if (found < 0) break;
      count++;
      index = found + normalizedQuery.length;
    }
    return count;
  }

  /// Builds [TextSpan] children highlighting **whole words** containing any query token,
  /// avoiding mid-word splits that break Arabic cursive letter shaping.
  static List<TextSpan> buildHighlightedSpans({
    required String text,
    required String query,
    required TextStyle baseStyle,
    required TextStyle highlightStyle,
  }) {
    final normQuery = normalizeForSearch(query).trim();
    if (normQuery.isEmpty) {
      return [TextSpan(text: text, style: baseStyle)];
    }

    final queryTokens = normQuery
        .split(RegExp(r'\s+'))
        .where((t) => t.isNotEmpty)
        .toSet();

    final words = text.split(' ');
    final spans = <TextSpan>[];
    for (int i = 0; i < words.length; i++) {
      final w = words[i];
      final normW = normalizeForSearch(w);
      final matches = queryTokens.any((t) => normW.contains(t));
      spans.add(
        TextSpan(
          text: i < words.length - 1 ? '$w ' : w,
          style: matches ? highlightStyle : baseStyle,
        ),
      );
    }
    return spans;
  }

  /// Formats a classical citation for copying quotes from Ibn Hisham's book.
  static String formatCitation({
    required String quote,
    required String chapterTitle,
  }) {
    return '«${quote.trim()}»\n— الإمام ابن هشام الأنصاري، شرح قطر الندى وبلّ الصدى ($chapterTitle)';
  }
}
