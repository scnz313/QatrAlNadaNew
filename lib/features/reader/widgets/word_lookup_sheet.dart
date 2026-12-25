import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design/app_colors.dart';
import '../../../core/design/app_typography.dart';
import '../../../core/widgets/agy_primitives.dart';
import '../../../data/models/book_models.dart';
import '../../../data/study_resources_repository.dart';
import '../../../state/providers.dart';

/// Sleek Antigravity bottom sheet showing classical *Naḥw* terminology cards
/// and offline Wiktionary/Kaikki.org Arabic→English meanings for a tapped word.
Future<void> showWordLookupSheet({
  required BuildContext context,
  required WordLookupResult result,
  required BookChapter chapter,
  required VoidCallback? onHighlightWord,
  required ValueChanged<int>? onOpenChapterById,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: false,
    backgroundColor: context.palette.surface,
    builder: (ctx) => _WordLookupSheet(
      result: result,
      chapter: chapter,
      onHighlightWord: onHighlightWord,
      onOpenChapterById: onOpenChapterById,
    ),
  );
}

class _WordLookupSheet extends ConsumerWidget {
  final WordLookupResult result;
  final BookChapter chapter;
  final VoidCallback? onHighlightWord;
  final ValueChanged<int>? onOpenChapterById;

  const _WordLookupSheet({
    required this.result,
    required this.chapter,
    required this.onHighlightWord,
    required this.onOpenChapterById,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final t = ref.watch(appStringsProvider);
    final useAr = ref.watch(readerSettingsProvider).useArabicNumerals;
    final term = result.glossaryTerm;
    final entries = result.dictionaryEntries;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        16,
        10,
        16,
        MediaQuery.viewPaddingOf(context).bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: p.inkSubtle.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              AgyCircleButton(
                icon: Icons.close_rounded,
                tooltip: t.close,
                size: 34,
                onPressed: () => Navigator.of(context).pop(),
              ),
              Expanded(
                child: Column(
                  children: [
                    Text(
                      term?.arabic ?? result.surfaceWord,
                      textDirection: TextDirection.rtl,
                      style: AppTypography.classicalHeading(
                        fontSize: 24,
                        color: p.ink,
                        height: 1.25,
                      ),
                    ),
                    if (result.matchedViaStem && result.matchedKey.isNotEmpty)
                      Text(
                        '${t.lemmaLabel}: ${result.matchedKey}',
                        style: TextStyle(
                          fontFamily: AppTypography.uiFont,
                          fontSize: 11.5,
                          color: p.inkMuted,
                        ),
                      ),
                  ],
                ),
              ),
              AgyCircleButton(
                icon: Icons.copy_rounded,
                tooltip: t.copyWithCitation,
                size: 34,
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: result.surfaceWord));
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(t.copiedExport)),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (term != null) ...[
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: p.surfaceElevated,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: p.border, width: 0.9),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: p.accentSoft,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          t.grammarTermBadge,
                          style: TextStyle(
                            fontFamily: AppTypography.uiFont,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                            color: p.ink,
                          ),
                        ),
                      ),
                      const Spacer(),
                      if (onOpenChapterById != null &&
                          term.chapterId != chapter.id)
                        TextButton(
                          style: TextButton.styleFrom(
                            visualDensity: VisualDensity.compact,
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                          ),
                          onPressed: () {
                            Navigator.of(context).pop();
                            onOpenChapterById!(term.chapterId);
                          },
                          child: Text(
                            t.chapterLabel(
                              term.chapterId,
                              useArabicIndic: useAr,
                            ),
                            style: const TextStyle(fontSize: 11.5),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      '${term.english}  ·  ${term.transliteration}',
                      style: TextStyle(
                        fontFamily: AppTypography.uiFont,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                        color: p.ink,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      _isolateArabicRuns(term.definition),
                      style: TextStyle(
                        fontFamily: AppTypography.uiFont,
                        fontSize: 13,
                        color: p.inkMuted,
                        height: 1.48,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
          if (entries.isNotEmpty) ...[
            AgyGroupedCard(
              color: p.surfaceElevated,
              children: entries.map((e) {
                return Padding(
                  padding: const EdgeInsets.all(13),
                  child: Directionality(
                    textDirection: TextDirection.ltr,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              e.pos.toUpperCase(),
                              style: TextStyle(
                                fontFamily: AppTypography.uiFont,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.4,
                                color: p.accent,
                              ),
                            ),
                            if (e.vocalized.isNotEmpty) ...[
                              const SizedBox(width: 8),
                              Text(
                                e.vocalized,
                                textDirection: TextDirection.rtl,
                                style: TextStyle(
                                  fontFamily: AppTypography.classicReadingFont,
                                  fontSize: 15,
                                  color: p.ink,
                                ),
                              ),
                            ],
                            if (e.root != null && e.root!.isNotEmpty) ...[
                              const Spacer(),
                              Text(
                                '${t.rootLabel}: ${e.root}',
                                style: TextStyle(
                                  fontFamily: AppTypography.uiFont,
                                  fontSize: 11,
                                  color: p.inkSubtle,
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 5),
                        for (int i = 0; i < e.glosses.length; i++)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 2),
                            child: Text(
                              '${i + 1}. ${e.glosses[i]}',
                              style: TextStyle(
                                fontFamily: AppTypography.uiFont,
                                fontSize: 13.5,
                                color: p.ink,
                                height: 1.4,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ] else if (term == null) ...[
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: p.surfaceElevated,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: p.border),
              ),
              child: Text(
                t.noDictionaryMatch,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: AppTypography.uiFont,
                  fontSize: 13.5,
                  color: p.inkMuted,
                ),
              ),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              if (onHighlightWord != null)
                Expanded(
                  child: FilledButton.tonalIcon(
                    onPressed: () {
                      Navigator.of(context).pop();
                      onHighlightWord!();
                    },
                    icon: const Icon(Icons.border_color_outlined, size: 16),
                    label: Text(t.highlightWordAction),
                  ),
                ),
              if (onHighlightWord != null) const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: () {
                  final report =
                      'Sharh Qatr al-Nada · Ch. ${chapter.id} (${chapter.title}) · Word: "${result.surfaceWord}" (matched: "${result.matchedKey}")';
                  Clipboard.setData(ClipboardData(text: report));
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(t.reportCopied)),
                  );
                },
                icon: const Icon(Icons.flag_outlined, size: 15),
                label: Text(t.reportMistake),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            t.attributionLexicon,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: AppTypography.uiFont,
              fontSize: 10.5,
              color: p.inkSubtle,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}

/// Wraps contiguous Arabic runs (including internal spaces) in Unicode RLI/PDI
/// isolates so parenthetical Arabic inside LTR glossary definitions never
/// scrambles across line breaks.
String _isolateArabicRuns(String text) {
  final arRun = RegExp(
    r'[\u0600-\u06FF\u0750-\u077F\u08A0-\u08FF]+'
    r'(?:\s+[\u0600-\u06FF\u0750-\u077F\u08A0-\u08FF]+)*',
  );
  return text.replaceAllMapped(arRun, (m) {
    final phrase = m.group(0)!;
    final safe = phrase.split(RegExp(r'\s+')).length <= 3
        ? phrase.replaceAll(RegExp(r'\s+'), '\u00A0')
        : phrase;
    return '\u2067$safe\u2069';
  });
}
