import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design/app_colors.dart';
import '../../core/design/app_typography.dart';
import '../../core/utils/arabic_text_utils.dart';
import '../../core/widgets/agy_primitives.dart';
import '../../data/study_resources_repository.dart';
import '../../state/providers.dart';

enum _DeckSource { all, glossary, notes }

class _StudyCard {
  final String id;
  final bool isGlossary;
  final String frontArabic;
  final String? backHeading;
  final String backBody;
  final int chapterIndex;
  final String? targetHighlightId;

  const _StudyCard({
    required this.id,
    required this.isGlossary,
    required this.frontArabic,
    this.backHeading,
    required this.backBody,
    required this.chapterIndex,
    this.targetHighlightId,
  });
}

/// Minimal monochrome flashcards review screen built directly from the user's
/// saved highlights/notes and the curated classical *Naḥw* glossary.
class FlashcardsScreen extends ConsumerStatefulWidget {
  final void Function(
    int chapterIndex, {
    String? targetHighlightId,
  }) onOpenChapter;

  const FlashcardsScreen({
    super.key,
    required this.onOpenChapter,
  });

  @override
  ConsumerState<FlashcardsScreen> createState() => _FlashcardsScreenState();
}

class _FlashcardsScreenState extends ConsumerState<FlashcardsScreen> {
  _DeckSource _source = _DeckSource.all;
  List<_StudyCard> _queue = const [];
  int _completedCount = 0;
  int _totalInitial = 0;
  bool _revealed = false;
  bool _initialized = false;
  int _shuffleSeed = 0;

  List<_StudyCard> _buildDeck(StudyResources resources, _DeckSource source) {
    final cards = <_StudyCard>[];

    if (source == _DeckSource.all || source == _DeckSource.notes) {
      final highlights = ref.read(highlightsProvider);
      for (final h in highlights) {
        final front = h.isStandalone
            ? (h.title?.isNotEmpty == true ? h.title! : (h.note ?? ''))
            : h.text;
        final back = h.isStandalone
            ? (h.note ?? '')
            : (h.hasNote ? h.note! : h.tags.join(' · '));
        if (front.trim().isEmpty) continue;
        cards.add(
          _StudyCard(
            id: 'h_${h.id}',
            isGlossary: false,
            frontArabic: front.trim(),
            backHeading: h.isStandalone ? h.title : null,
            backBody: back.trim(),
            chapterIndex: h.chapterIndex,
            targetHighlightId: h.id,
          ),
        );
      }
    }

    if (source == _DeckSource.all || source == _DeckSource.glossary) {
      // Deduplicate by (english + chapterId) so definite/indefinite pairs don't repeat.
      final seen = <String>{};
      for (final entry in resources.glossary.values) {
        final sig = '${entry.english}|${entry.chapterId}';
        if (!seen.add(sig)) continue;
        cards.add(
          _StudyCard(
            id: 'g_${entry.key}',
            isGlossary: true,
            frontArabic: entry.arabic,
            backHeading: '${entry.english}  ·  ${entry.transliteration}',
            backBody: entry.definition,
            chapterIndex: (entry.chapterId - 1).clamp(0, 89),
          ),
        );
      }
    }

    if (_shuffleSeed > 0 && cards.length > 1) {
      cards.shuffle(Random(_shuffleSeed));
    }
    return cards;
  }

  void _resetDeck(StudyResources resources, {bool shuffle = false}) {
    setState(() {
      if (shuffle) _shuffleSeed++;
      _queue = _buildDeck(resources, _source);
      _totalInitial = _queue.length;
      _completedCount = 0;
      _revealed = false;
      _initialized = true;
    });
  }

  void _markGotIt() {
    if (_queue.isEmpty) return;
    setState(() {
      _queue = _queue.sublist(1);
      _completedCount++;
      _revealed = false;
    });
  }

  void _reviewAgain() {
    if (_queue.isEmpty) return;
    setState(() {
      final first = _queue.first;
      final rest = _queue.sublist(1);
      _queue = [...rest, first];
      _revealed = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final t = ref.watch(appStringsProvider);
    final useAr = ref.watch(readerSettingsProvider).useArabicNumerals;
    final resourcesAsync = ref.watch(studyResourcesProvider);

    return Scaffold(
      backgroundColor: p.canvas,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
              child: Row(
                children: [
                  AgyCircleButton(
                    icon: Icons.arrow_back_rounded,
                    tooltip: t.back,
                    size: 36,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      t.studyFlashcards,
                      style: TextStyle(
                        fontFamily: AppTypography.uiFont,
                        fontSize: 16.5,
                        fontWeight: FontWeight.w600,
                        color: p.ink,
                      ),
                    ),
                  ),
                  if (resourcesAsync.hasValue)
                    AgyCircleButton(
                      icon: Icons.shuffle_rounded,
                      tooltip: t.shuffleCards,
                      size: 36,
                      onPressed: () =>
                          _resetDeck(resourcesAsync.value!, shuffle: true),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
              child: AgySegmentedToggle<_DeckSource>(
                value: _source,
                items: [
                  (_DeckSource.all, t.flashcardsAll),
                  (_DeckSource.glossary, t.flashcardsGlossary),
                  (_DeckSource.notes, t.flashcardsNotes),
                ],
                onChanged: (next) {
                  setState(() => _source = next);
                  final res = resourcesAsync.valueOrNull;
                  if (res != null) _resetDeck(res);
                },
              ),
            ),
            Divider(height: 0.75, color: p.divider),
            Expanded(
              child: resourcesAsync.when(
                loading: () => const AgyLoadingState(),
                error: (_, __) => AgyEmptyState(
                  icon: Icons.error_outline_rounded,
                  title: t.loadErrorTitle,
                  message: t.loadBookErrorBody,
                ),
                data: (resources) {
                  if (!_initialized) {
                    _queue = _buildDeck(resources, _source);
                    _totalInitial = _queue.length;
                    _initialized = true;
                  }

                  if (_totalInitial == 0) {
                    return AgyEmptyState(
                      icon: Icons.style_outlined,
                      title: t.emptyFlashcardsTitle,
                      message: t.emptyFlashcardsNotesBody,
                    );
                  }

                  if (_queue.isEmpty) {
                    return AgyEmptyState(
                      icon: Icons.check_circle_outline_rounded,
                      title: t.sessionCompleteTitle,
                      message: t.sessionCompleteBody(
                        _totalInitial,
                        useArabicIndic: useAr,
                      ),
                      actionLabel: t.restartSession,
                      onAction: () => _resetDeck(resources),
                    );
                  }

                  final card = _queue.first;
                  final currentNum =
                      (_completedCount + 1).clamp(1, _totalInitial);
                  final progress = _totalInitial > 0
                      ? (_completedCount / _totalInitial).clamp(0.0, 1.0)
                      : 0.0;

                  return Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 520),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                Text(
                                  card.isGlossary
                                      ? t.grammarTermBadge
                                      : t.tabHighlights,
                                  style: TextStyle(
                                    fontFamily: AppTypography.uiFont,
                                    fontSize: 11.5,
                                    color: p.inkSubtle,
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  '${ArabicTextUtils.formatNumber(currentNum, useArabicIndic: useAr)} / ${ArabicTextUtils.formatNumber(_totalInitial, useArabicIndic: useAr)}',
                                  style: TextStyle(
                                    fontFamily: AppTypography.uiFont,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: p.inkMuted,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            LinearProgressIndicator(
                              value: progress,
                              minHeight: 1.5,
                              backgroundColor: p.divider,
                              color: p.inkMuted,
                            ),
                            const SizedBox(height: 22),
                            Expanded(
                              child: Material(
                                color: p.surfaceElevated,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                  side:
                                      BorderSide(color: p.border, width: 0.85),
                                ),
                                clipBehavior: Clip.antiAlias,
                                child: InkWell(
                                  onTap: () =>
                                      setState(() => _revealed = !_revealed),
                                  child: Padding(
                                    padding: const EdgeInsets.all(24),
                                    child: Center(
                                      child: SingleChildScrollView(
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(
                                              card.frontArabic,
                                              textDirection: TextDirection.rtl,
                                              textAlign: TextAlign.center,
                                              style: AppTypography
                                                  .classicalHeading(
                                                fontSize:
                                                    card.isGlossary ? 30 : 22,
                                                color: p.ink,
                                                height: 1.6,
                                              ),
                                            ),
                                            if (_revealed) ...[
                                              const SizedBox(height: 20),
                                              Container(
                                                width: 36,
                                                height: 0.75,
                                                color: p.divider,
                                              ),
                                              const SizedBox(height: 20),
                                              if (card.backHeading != null &&
                                                  card.backHeading!
                                                      .isNotEmpty) ...[
                                                Directionality(
                                                  textDirection:
                                                      TextDirection.ltr,
                                                  child: Text(
                                                    ArabicTextUtils
                                                        .isolateArabicRuns(
                                                      card.backHeading!,
                                                    ),
                                                    textAlign: TextAlign.center,
                                                    style: TextStyle(
                                                      fontFamily:
                                                          AppTypography.uiFont,
                                                      fontSize: 15.5,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color: p.ink,
                                                      height: 1.4,
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(height: 8),
                                              ],
                                              if (card.backBody.isNotEmpty)
                                                Directionality(
                                                  textDirection: card.isGlossary
                                                      ? TextDirection.ltr
                                                      : t.lang.textDirection,
                                                  child: Text(
                                                    ArabicTextUtils
                                                        .isolateArabicRuns(
                                                      card.backBody,
                                                    ),
                                                    textAlign: TextAlign.center,
                                                    style: TextStyle(
                                                      fontFamily:
                                                          AppTypography.uiFont,
                                                      fontSize: 14,
                                                      color: p.inkMuted,
                                                      height: 1.55,
                                                    ),
                                                  ),
                                                ),
                                              const SizedBox(height: 16),
                                              TextButton(
                                                onPressed: () {
                                                  Navigator.of(context).pop();
                                                  widget.onOpenChapter(
                                                    card.chapterIndex,
                                                    targetHighlightId:
                                                        card.targetHighlightId,
                                                  );
                                                },
                                                child: Text(
                                                  '${t.openSourceChapter} · ${t.chapterLabel(card.chapterIndex + 1, useArabicIndic: useAr)}',
                                                  style: TextStyle(
                                                    fontSize: 12.5,
                                                    color: p.inkMuted,
                                                  ),
                                                ),
                                              ),
                                            ] else ...[
                                              const SizedBox(height: 24),
                                              Text(
                                                t.tapToReveal,
                                                style: TextStyle(
                                                  fontFamily:
                                                      AppTypography.uiFont,
                                                  fontSize: 12,
                                                  color: p.inkSubtle,
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 18),
                            if (_revealed)
                              Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton(
                                      onPressed: _reviewAgain,
                                      child: Text(t.reviewAgain),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: FilledButton(
                                      onPressed: _markGotIt,
                                      child: Text(t.gotIt),
                                    ),
                                  ),
                                ],
                              )
                            else
                              FilledButton(
                                onPressed: () =>
                                    setState(() => _revealed = true),
                                child: Text(t.tapToReveal),
                              ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
