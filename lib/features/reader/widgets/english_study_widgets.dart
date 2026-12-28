import 'package:material_ui/material_ui.dart';

import '../../../core/design/app_colors.dart';
import '../../../core/design/app_typography.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/utils/arabic_text_utils.dart';
import '../../../data/models/book_models.dart';
import '../../../data/study_resources_repository.dart';

/// Parsed structural piece of a pilot English translation paragraph so raw
/// `[Matn:]` and `[Note: ...]` markers never appear verbatim in prose.
enum EnglishPieceKind { prose, matn, note }

class EnglishPiece {
  final EnglishPieceKind kind;
  final String text;

  const EnglishPiece(this.kind, this.text);
}

/// Splits raw pilot translation strings containing `[Matn:]` or `[Note: ...]`
/// into cleanly styled editorial pieces.
List<EnglishPiece> parseEnglishPieces(String raw) {
  final trimmed = raw.trim();
  if (trimmed.isEmpty) return const [];

  final marker = RegExp(r'\[Matn:\]|\[Note:\s*([^\]]*)\]');
  final pieces = <EnglishPiece>[];
  var cursor = 0;
  var currentKind = EnglishPieceKind.prose;

  for (final match in marker.allMatches(trimmed)) {
    if (match.start > cursor) {
      final chunk = trimmed.substring(cursor, match.start).trim();
      if (chunk.isNotEmpty) {
        pieces.add(EnglishPiece(currentKind, chunk));
      }
    }
    final token = match.group(0)!;
    if (token == '[Matn:]') {
      currentKind = EnglishPieceKind.matn;
    } else {
      final noteBody = (match.group(1) ?? '').trim();
      if (noteBody.isNotEmpty) {
        pieces.add(EnglishPiece(EnglishPieceKind.note, noteBody));
      }
      // Continue subsequent text as prose (or stay in matn if already in matn).
    }
    cursor = match.end;
  }

  if (cursor < trimmed.length) {
    final tail = trimmed.substring(cursor).trim();
    if (tail.isNotEmpty) {
      pieces.add(EnglishPiece(currentKind, tail));
    }
  }
  return pieces;
}

/// Converts hyphenated interlinear tokens (`the-word`, `in-the-name-of`) into
/// calm natural phrases while preserving Arabic transliteration prefixes like
/// `al-Nada` or `al-ʿUqaylī`.
String formatWordGloss(String raw) {
  final trimmed = raw.trim();
  if (trimmed == '[Matn]' || trimmed == '[Matn:]') return 'Matn';
  return trimmed.replaceAllMapped(
    RegExp(r'(?<!\bal)-'),
    (_) => ' ',
  );
}

/// Borderless, minimal inline switcher shown on the reading page only when
/// English study mode is active. Keeps switching between Parallel and
/// Word-by-Word effortless without leaving the book.
class InlineTranslationBar extends StatelessWidget {
  final EnglishReadingMode mode;
  final AppStrings strings;
  final ValueChanged<EnglishReadingMode> onModeChanged;
  final VoidCallback onDraftInfoTap;
  final VoidCallback onClose;

  const InlineTranslationBar({
    super.key,
    required this.mode,
    required this.strings,
    required this.onModeChanged,
    required this.onDraftInfoTap,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Directionality(
      textDirection: strings.lang.textDirection,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Row(
          children: [
            Flexible(
              flex: 0,
              child: _ModeTab(
                label: strings.parallelShort,
                selected: mode == EnglishReadingMode.parallel,
                onTap: () => onModeChanged(EnglishReadingMode.parallel),
              ),
            ),
            const SizedBox(width: 12),
            Flexible(
              flex: 0,
              child: _ModeTab(
                label: strings.wordByWordShort,
                selected: mode == EnglishReadingMode.wordByWord,
                onTap: () => onModeChanged(EnglishReadingMode.wordByWord),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onDraftInfoTap,
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            strings.aiDraftShort,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: AppTypography.uiFont,
                              fontSize: 11,
                              color: p.inkSubtle,
                            ),
                          ),
                        ),
                        const SizedBox(width: 3),
                        Icon(
                          Icons.info_outline_rounded,
                          size: 13,
                          color: p.inkSubtle,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 2),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onClose,
              child: Tooltip(
                message: strings.hideTranslationShort,
                child: Padding(
                  padding: const EdgeInsets.all(6),
                  child: Icon(
                    Icons.close_rounded,
                    size: 16,
                    color: p.inkMuted,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ModeTab extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ModeTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: IntrinsicWidth(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontFamily: AppTypography.uiFont,
                  fontSize: 12.5,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                  color: selected ? p.ink : p.inkSubtle,
                ),
              ),
              const SizedBox(height: 4),
              AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                height: 1.5,
                decoration: BoxDecoration(
                  color: selected ? p.ink : Colors.transparent,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Seamless, borderless parallel English translation rendered directly on the
/// same surface beneath the Arabic passage — no nested box and no side stripe.
class ParallelEnglishBlock extends StatelessWidget {
  final String englishText;
  final bool isMatn;
  final bool showTopRule;
  final String matnLabel;

  const ParallelEnglishBlock({
    super.key,
    required this.englishText,
    required this.isMatn,
    this.showTopRule = true,
    this.matnLabel = 'Matn',
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final pieces = parseEnglishPieces(englishText);
    if (pieces.isEmpty) return const SizedBox.shrink();

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Padding(
        padding: EdgeInsets.only(
          top: isMatn ? 12 : 10,
          bottom: isMatn ? 2 : 10,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (showTopRule)
              Padding(
                padding: const EdgeInsets.only(bottom: 11),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    width: isMatn ? 28 : 36,
                    height: 0.75,
                    color: p.divider,
                  ),
                ),
              ),
            for (int i = 0; i < pieces.length; i++) ...[
              if (i > 0) const SizedBox(height: 10),
              _buildPiece(p, pieces[i]),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildPiece(AgyPalette p, EnglishPiece piece) {
    switch (piece.kind) {
      case EnglishPieceKind.matn:
        // Inside an already-labeled Matn card, render cleanly with no repeat header.
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!isMatn) ...[
              Text(
                matnLabel,
                style: TextStyle(
                  fontFamily: AppTypography.uiFont,
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: p.inkSubtle,
                ),
              ),
              const SizedBox(height: 3),
            ],
            Text(
              ArabicTextUtils.isolateArabicRuns(piece.text),
              style: TextStyle(
                fontFamily: AppTypography.uiFont,
                fontSize: 14.2,
                fontWeight: FontWeight.w400,
                color: p.ink.withValues(alpha: isMatn ? 0.78 : 0.84),
                height: 1.62,
              ),
            ),
          ],
        );
      case EnglishPieceKind.note:
        return Text(
          ArabicTextUtils.isolateArabicRuns(piece.text),
          style: TextStyle(
            fontFamily: AppTypography.uiFont,
            fontSize: 12,
            fontStyle: FontStyle.italic,
            color: p.inkSubtle,
            height: 1.5,
          ),
        );
      case EnglishPieceKind.prose:
        return Text(
          ArabicTextUtils.isolateArabicRuns(piece.text),
          style: TextStyle(
            fontFamily: AppTypography.uiFont,
            fontSize: 14.2,
            fontWeight: FontWeight.w400,
            color: isMatn ? p.ink.withValues(alpha: 0.78) : p.inkMuted,
            height: 1.62,
          ),
        );
    }
  }
}

/// Pure open-canvas RTL interlinear word-by-word view: zero boxed word pills
/// and zero blue blocks. *Naḥw* grammar terms carry a delicate monochrome
/// hairline below the Arabic word; every word opens [WordLookupSheet] on tap.
class WordByWordInterlinearView extends StatefulWidget {
  final List<(String, String)> pairs;
  final String? smoothEnglish;
  final String fontFamily;
  final double fontSize;
  final bool showTashkeel;
  final bool isMatn;
  final StudyResources resources;
  final AppStrings strings;
  final String? searchQuery;
  final bool isActiveSearchMatch;
  final ValueChanged<String> onTapWord;

  const WordByWordInterlinearView({
    super.key,
    required this.pairs,
    this.smoothEnglish,
    required this.fontFamily,
    required this.fontSize,
    required this.showTashkeel,
    required this.isMatn,
    required this.resources,
    required this.strings,
    this.searchQuery,
    this.isActiveSearchMatch = false,
    required this.onTapWord,
  });

  @override
  State<WordByWordInterlinearView> createState() =>
      _WordByWordInterlinearViewState();
}

class _WordByWordInterlinearViewState extends State<WordByWordInterlinearView> {
  bool _expandedSmooth = false;

  Set<int> _computeMatchedIndices() {
    final rawQ = widget.searchQuery?.trim() ?? '';
    if (rawQ.isEmpty) return const {};
    final normQ = ArabicTextUtils.normalizeForSearch(rawQ);
    if (normQ.isEmpty) return const {};
    final qParts =
        normQ.split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList();
    if (qParts.isEmpty) return const {};

    final normTokens = widget.pairs
        .map((pair) => ArabicTextUtils.normalizeForSearch(pair.$1))
        .toList(growable: false);
    final matched = <int>{};
    if (qParts.length == 1) {
      final needle = qParts.first;
      for (int i = 0; i < normTokens.length; i++) {
        if (normTokens[i].contains(needle)) {
          matched.add(i);
        }
      }
      return matched;
    }

    for (int i = 0; i <= normTokens.length - qParts.length; i++) {
      bool ok = true;
      for (int j = 0; j < qParts.length; j++) {
        if (!normTokens[i + j].contains(qParts[j])) {
          ok = false;
          break;
        }
      }
      if (ok) {
        for (int j = 0; j < qParts.length; j++) {
          matched.add(i + j);
        }
      }
    }
    return matched;
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final arFontSize = AppTypography.effectiveFontSize(
      widget.fontFamily,
      (widget.fontSize - 0.5).clamp(16, 29),
    );
    final hasSmooth =
        widget.smoothEnglish != null && widget.smoothEnglish!.trim().isNotEmpty;
    final autoShowSmooth = hasSmooth && widget.pairs.length <= 45;
    final matchedIndices = _computeMatchedIndices();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Directionality(
          textDirection: TextDirection.rtl,
          child: Wrap(
            spacing: 14,
            runSpacing: 18,
            children: List.generate(widget.pairs.length, (idx) {
              final pair = widget.pairs[idx];
              final arRaw = pair.$1;
              final glossDisplay = formatWordGloss(pair.$2);
              final isMarkerToken =
                  pair.$2.trim() == '[Matn]' && arRaw.trim() == 'ص';

              if (isMarkerToken) {
                return Padding(
                  padding: const EdgeInsets.only(top: 10, left: 2, right: 2),
                  child: Text(
                    widget.strings.matnLabel,
                    style: TextStyle(
                      fontFamily: AppTypography.uiFont,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: p.inkSubtle,
                    ),
                  ),
                );
              }

              final arDisplay = widget.showTashkeel
                  ? arRaw
                  : ArabicTextUtils.stripTashkeel(arRaw);
              final cleaned = ArabicTextUtils.cleanWordForLookup(arRaw);
              final isGlossary = widget.resources.glossary.containsKey(
                ArabicTextUtils.normalizeForSearch(cleaned),
              );
              final isSearchHit = matchedIndices.contains(idx);

              return Material(
                color: isSearchHit ? p.searchMatchBg : Colors.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                  side: isSearchHit && widget.isActiveSearchMatch
                      ? BorderSide(
                          color: p.searchMatchInk.withValues(alpha: 0.45),
                          width: 0.8,
                        )
                      : BorderSide.none,
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () =>
                      widget.onTapWord(cleaned.isNotEmpty ? cleaned : arRaw),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 3,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          arDisplay,
                          textDirection: TextDirection.rtl,
                          style: TextStyle(
                            fontFamily: widget.fontFamily,
                            fontSize: arFontSize,
                            fontWeight: widget.isMatn
                                ? FontWeight.w700
                                : ((isGlossary || isSearchHit)
                                    ? FontWeight.w600
                                    : FontWeight.w400),
                            color: isSearchHit
                                ? p.searchMatchInk
                                : (widget.isMatn
                                    ? p.readingInkMatn
                                    : (isGlossary ? p.ink : p.readingInk)),
                            height: 1.38,
                          ),
                        ),
                        const SizedBox(height: 1),
                        Container(
                          width: isGlossary ? 16 : 0,
                          height: 1,
                          margin: EdgeInsets.only(bottom: isGlossary ? 3 : 2),
                          color: isGlossary
                              ? p.inkMuted.withValues(alpha: 0.55)
                              : Colors.transparent,
                        ),
                        Text(
                          glossDisplay,
                          textDirection: TextDirection.ltr,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: AppTypography.uiFont,
                            fontSize: 11,
                            color: isSearchHit ? p.searchMatchInk : p.inkMuted,
                            height: 1.25,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
        if (autoShowSmooth)
          ParallelEnglishBlock(
            englishText: widget.smoothEnglish!,
            isMatn: widget.isMatn,
            matnLabel: widget.strings.matnLabel,
          )
        else if (hasSmooth) ...[
          const SizedBox(height: 12),
          Directionality(
            textDirection: widget.strings.lang.textDirection,
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() => _expandedSmooth = !_expandedSmooth),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _expandedSmooth
                            ? widget.strings.hideFullTranslation
                            : widget.strings.showFullTranslation,
                        style: TextStyle(
                          fontFamily: AppTypography.uiFont,
                          fontSize: 12,
                          color: p.inkSubtle,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        _expandedSmooth
                            ? Icons.keyboard_arrow_up_rounded
                            : Icons.keyboard_arrow_down_rounded,
                        size: 16,
                        color: p.inkSubtle,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (_expandedSmooth)
            ParallelEnglishBlock(
              englishText: widget.smoothEnglish!,
              isMatn: widget.isMatn,
              showTopRule: false,
              matnLabel: widget.strings.matnLabel,
            ),
        ],
      ],
    );
  }
}

/// Quiet borderless one-line coverage notice fallback when a paragraph has no translation.
class PilotCoverageNotice extends StatelessWidget {
  final AppStrings strings;

  const PilotCoverageNotice({super.key, required this.strings});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Directionality(
      textDirection: strings.lang.textDirection,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Text(
          strings.pilotShortNotice,
          style: TextStyle(
            fontFamily: AppTypography.uiFont,
            fontSize: 12,
            color: p.inkSubtle,
            height: 1.45,
          ),
        ),
      ),
    );
  }
}
