import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/models/book_models.dart';
import '../design/app_colors.dart';
import 'arabic_text_utils.dart';

/// Pure utility that composes exact inline [TextSpan]s for a single display
/// segment (either vowelled raw Arabic or tashkeel-stripped Arabic), combining:
/// 1. User span highlights (multiple per paragraph, overlapping safely).
/// 2. Search-match highlights (both in-chapter find and cross-book search).
/// 3. Optional tap handlers for dictionary lookup or editing an existing highlight.
///
/// Notice: to preserve Arabic cursive letter shaping, spans are split strictly
/// along highlight/word boundaries and never break ligatures unnecessarily when
/// no boundary falls inside a word.
class HighlightSpanBuilder {
  HighlightSpanBuilder._();

  /// Resolves a [HighlightEntry]'s canonical `[start, end)` inside [rawParagraph]
  /// (falling back to phrase lookup if legacy/imported entry has no offsets).
  /// Returns `null` if it's a standalone note or a legacy whole-paragraph entry.
  static (int, int)? resolveRawSpan(
    HighlightEntry entry,
    String rawParagraph,
  ) {
    if (entry.isStandalone) return null;
    if (entry.hasSpan) {
      final s = entry.startOffset!.clamp(0, rawParagraph.length);
      final e = entry.endOffset!.clamp(s, rawParagraph.length);
      if (e > s) return (s, e);
    }
    return null;
  }

  /// Projects raw `[start, end)` intervals intersecting `[segStartInRaw, segEndInRaw)`
  /// onto `[0, displayText.length)` (handling `showTashkeel == false` accurately).
  static List<({int start, int end, HighlightEntry entry})> projectToDisplay({
    required String rawParagraph,
    required int segStartInRaw,
    required int segEndInRaw,
    required bool showTashkeel,
    required List<HighlightEntry> highlights,
  }) {
    final segRaw = rawParagraph.substring(
      segStartInRaw.clamp(0, rawParagraph.length),
      segEndInRaw.clamp(
          segStartInRaw.clamp(0, rawParagraph.length), rawParagraph.length),
    );
    final rawToDisp = showTashkeel
        ? null
        : ArabicTextUtils.stripTashkeelWithMap(segRaw).rawToStripped;
    final dispLen = rawToDisp != null ? rawToDisp.last : segRaw.length;

    final out = <({int start, int end, HighlightEntry entry})>[];
    for (final h in highlights) {
      final span = resolveRawSpan(h, rawParagraph);
      if (span == null) continue;
      final rStart = span.$1;
      final rEnd = span.$2;
      if (rEnd <= segStartInRaw || rStart >= segEndInRaw) continue;

      final localStart = (rStart - segStartInRaw).clamp(0, segRaw.length);
      final localEnd = (rEnd - segStartInRaw).clamp(localStart, segRaw.length);
      final dStart = rawToDisp != null ? rawToDisp[localStart] : localStart;
      final dEnd = rawToDisp != null ? rawToDisp[localEnd] : localEnd;
      if (dEnd > dStart && dStart < dispLen) {
        out.add((
          start: dStart.clamp(0, dispLen),
          end: dEnd.clamp(0, dispLen),
          entry: h,
        ));
      }
    }
    return out;
  }

  /// Builds composed [TextSpan]s for [displayText] with user span highlights,
  /// search matches, and optional word tap/highlight tap recognizers.
  ///
  /// The caller owns any created [GestureRecognizer]s via [recognizersOut] and
  /// must dispose them when the widget rebuilds or unmounts.
  static List<TextSpan> build({
    required String displayText,
    required TextStyle baseStyle,
    required AgyPalette palette,
    required List<({int start, int end, HighlightEntry entry})> userRanges,
    String? searchQuery,
    required bool isActiveSearchMatch,
    String? flashingHighlightId,
    bool enableWordTap = false,
    void Function(String tappedWord, int displayOffset)? onWordTap,
    void Function(HighlightEntry entry)? onHighlightTap,
    required List<GestureRecognizer> recognizersOut,
  }) {
    if (displayText.isEmpty) {
      return const [];
    }

    // Determine which characters belong to search-matched whole words.
    final searchMatched = List<bool>.filled(displayText.length, false);
    final normQuery = searchQuery == null
        ? ''
        : ArabicTextUtils.normalizeForSearch(searchQuery).trim();
    if (normQuery.isNotEmpty) {
      final queryTokens =
          normQuery.split(RegExp(r'\s+')).where((t) => t.isNotEmpty).toSet();
      for (final m in RegExp(r'\S+').allMatches(displayText)) {
        final normW = ArabicTextUtils.normalizeForSearch(m.group(0)!);
        if (queryTokens.any((t) => normW.contains(t))) {
          for (int i = m.start; i < m.end; i++) {
            searchMatched[i] = true;
          }
        }
      }
    }

    // Fast path: no user highlights, no search, no word tap.
    if (userRanges.isEmpty && normQuery.isEmpty && !enableWordTap) {
      return [TextSpan(text: displayText, style: baseStyle)];
    }

    // Map each char index to the top-most (most recently created) user highlight.
    final topHighlight = List<HighlightEntry?>.filled(displayText.length, null);
    for (final r in userRanges.reversed) {
      for (int i = r.start; i < r.end && i < displayText.length; i++) {
        topHighlight[i] = r.entry;
      }
    }

    // Word boundaries for clean tap-a-word dictionary lookup & Arabic shaping.
    final wordSpans = enableWordTap
        ? RegExp(r'\S+').allMatches(displayText).toList(growable: false)
        : const <RegExpMatch>[];

    List<TextSpan> spans = [];

    if (!enableWordTap) {
      // Group contiguous runs with identical (highlight, searchMatch) styling.
      var runStart = 0;
      for (int i = 1; i <= displayText.length; i++) {
        final changed = i == displayText.length ||
            topHighlight[i]?.id != topHighlight[runStart]?.id ||
            searchMatched[i] != searchMatched[runStart];
        if (!changed) continue;
        final h = topHighlight[runStart];
        final isSearch = searchMatched[runStart];
        spans.add(
          _makeSpan(
            text: displayText.substring(runStart, i),
            baseStyle: baseStyle,
            palette: palette,
            highlight: h,
            isSearch: isSearch,
            isActiveSearch: isActiveSearchMatch,
            isFlashing: h != null && h.id == flashingHighlightId,
            onTap: h != null && onHighlightTap != null
                ? () => onHighlightTap(h)
                : null,
            recognizersOut: recognizersOut,
          ),
        );
        runStart = i;
      }
      return spans;
    }

    // Word-by-word mode with tap recognizers (keeps each word intact so Arabic
    // cursive shaping inside words is NEVER broken!).
    var cursor = 0;
    for (final m in wordSpans) {
      if (m.start > cursor) {
        final gapHighlight = topHighlight[cursor];
        final gapSearch = searchMatched[cursor];
        spans.add(
          _makeSpan(
            text: displayText.substring(cursor, m.start),
            baseStyle: baseStyle,
            palette: palette,
            highlight: gapHighlight,
            isSearch: gapSearch,
            isActiveSearch: isActiveSearchMatch,
            isFlashing:
                gapHighlight != null && gapHighlight.id == flashingHighlightId,
            onTap: null,
            recognizersOut: recognizersOut,
          ),
        );
      }

      // Check highlight/search across the word (prefer highlight at first non-null char).
      HighlightEntry? wordHighlight;
      bool wordSearch = false;
      for (int i = m.start; i < m.end; i++) {
        wordHighlight ??= topHighlight[i];
        if (searchMatched[i]) wordSearch = true;
      }
      final rawWord = m.group(0)!;
      final cleaned = ArabicTextUtils.cleanWordForLookup(rawWord);

      VoidCallback? tapCb;
      if (wordHighlight != null && onHighlightTap != null) {
        final target = wordHighlight;
        tapCb = () => onHighlightTap(target);
      } else if (cleaned.isNotEmpty && onWordTap != null) {
        final offset = m.start;
        tapCb = () => onWordTap(cleaned, offset);
      }

      spans.add(
        _makeSpan(
          text: rawWord,
          baseStyle: baseStyle,
          palette: palette,
          highlight: wordHighlight,
          isSearch: wordSearch,
          isActiveSearch: isActiveSearchMatch,
          isFlashing:
              wordHighlight != null && wordHighlight.id == flashingHighlightId,
          onTap: tapCb,
          recognizersOut: recognizersOut,
        ),
      );
      cursor = m.end;
    }

    if (cursor < displayText.length) {
      final tailHighlight = topHighlight[cursor];
      spans.add(
        _makeSpan(
          text: displayText.substring(cursor),
          baseStyle: baseStyle,
          palette: palette,
          highlight: tailHighlight,
          isSearch: searchMatched[cursor],
          isActiveSearch: isActiveSearchMatch,
          isFlashing:
              tailHighlight != null && tailHighlight.id == flashingHighlightId,
          onTap: null,
          recognizersOut: recognizersOut,
        ),
      );
    }

    return spans;
  }

  static TextSpan _makeSpan({
    required String text,
    required TextStyle baseStyle,
    required AgyPalette palette,
    required HighlightEntry? highlight,
    required bool isSearch,
    required bool isActiveSearch,
    required bool isFlashing,
    required VoidCallback? onTap,
    required List<GestureRecognizer> recognizersOut,
  }) {
    var style = baseStyle;
    if (highlight != null) {
      final baseBg = palette.highlightColorFor(highlight.colorToken);
      style = style.copyWith(
        backgroundColor:
            isFlashing ? palette.accent.withValues(alpha: 0.40) : baseBg,
        decoration: highlight.hasNote ? TextDecoration.underline : null,
        decorationStyle: TextDecorationStyle.dotted,
        decorationColor: palette
            .highlightSwatchFor(highlight.colorToken)
            .withValues(alpha: 0.75),
        decorationThickness: 1.4,
      );
    }
    if (isSearch) {
      style = style.copyWith(
        backgroundColor: isActiveSearch
            ? palette.dotOrange.withValues(alpha: 0.42)
            : palette.searchMatchBg,
        color: palette.searchMatchInk,
        fontWeight: FontWeight.w700,
      );
    }

    TapGestureRecognizer? recognizer;
    if (onTap != null) {
      recognizer = TapGestureRecognizer()..onTap = onTap;
      recognizersOut.add(recognizer);
    }

    return TextSpan(
      text: text,
      style: style,
      recognizer: recognizer,
    );
  }
}
