import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design/app_colors.dart';
import '../../core/design/app_typography.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/utils/arabic_text_utils.dart';
import '../../core/widgets/agy_primitives.dart';
import '../../data/models/flashcard_models.dart';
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

/// Minimal monochrome flashcards review screen with persistent SM-2 spaced
/// repetition backed by local `SharedPreferences`.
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
  int _sourceCardCount = 0;
  bool _revealed = false;
  bool _initialized = false;
  bool _practiceAhead = false;
  bool _sessionInteracted = false;
  int _shuffleSeed = 0;

  List<_StudyCard> _buildAllCards(
    StudyResources resources,
    _DeckSource source,
  ) {
    final cards = <_StudyCard>[];

    final t = AppStrings.of(
      AppLanguage.fromCode(ref.read(readerSettingsProvider).appLanguage),
    );
    if (source == _DeckSource.all || source == _DeckSource.notes) {
      final highlights = ref.read(highlightsProvider);
      for (final h in highlights) {
        final front = h.isStandalone
            ? (h.title?.isNotEmpty == true ? h.title! : (h.note ?? ''))
            : h.text;
        final back = h.isStandalone
            ? (h.note ?? '')
            : (h.hasNote ? h.note! : h.tags.map(t.noteTagLabel).join(' · '));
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

    return cards;
  }

  List<_StudyCard> _buildQueue(
    List<_StudyCard> allCards,
    Map<String, FlashcardReviewState> reviews, {
    required bool practiceAhead,
  }) {
    final now = DateTime.now();
    final selected = practiceAhead
        ? List<_StudyCard>.from(allCards)
        : allCards.where((c) => reviews[c.id]?.isDue(now) ?? true).toList();

    if (_shuffleSeed > 0 && selected.length > 1) {
      selected.shuffle(Random(_shuffleSeed));
      return selected;
    }

    // Overdue reviewed cards come first (earliest due first), followed by new cards.
    final overdue = <_StudyCard>[];
    final fresh = <_StudyCard>[];
    for (final c in selected) {
      final st = reviews[c.id];
      if (st != null && !st.isNew) {
        overdue.add(c);
      } else {
        fresh.add(c);
      }
    }
    overdue.sort(
      (a, b) => (reviews[a.id]?.dueAtMs ?? 0).compareTo(
        reviews[b.id]?.dueAtMs ?? 0,
      ),
    );
    return [...overdue, ...fresh];
  }

  void _resetDeck(
    StudyResources resources, {
    bool shuffle = false,
    bool practiceAhead = false,
  }) {
    final reviews = ref.read(flashcardReviewsProvider);
    final allCards = _buildAllCards(resources, _source);
    setState(() {
      if (shuffle) _shuffleSeed++;
      _practiceAhead = practiceAhead;
      _sourceCardCount = allCards.length;
      _queue = _buildQueue(allCards, reviews, practiceAhead: practiceAhead);
      _totalInitial = _queue.length;
      _completedCount = 0;
      _revealed = false;
      _initialized = true;
      _sessionInteracted = false;
    });
  }

  void _gradeCurrent(ReviewQuality quality) {
    if (_queue.isEmpty) return;
    final card = _queue.first;
    _sessionInteracted = true;
    ref.read(flashcardReviewsProvider.notifier).grade(card.id, quality);
    setState(() {
      final rest = _queue.sublist(1);
      if (quality == ReviewQuality.again) {
        // Re-insert near the front so lapsed cards are recalled while still fresh.
        final insertAt = min(3, rest.length);
        _queue = [
          ...rest.sublist(0, insertAt),
          card,
          ...rest.sublist(insertAt),
        ];
      } else {
        _queue = rest;
        _completedCount++;
      }
      _revealed = false;
    });
  }

  Future<void> _confirmReset(
    StudyResources resources,
    AppStrings t,
  ) async {
    final p = context.palette;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: p.surfaceElevated,
        title: Text(
          t.resetReviewTitle,
          style: TextStyle(
            fontFamily: AppTypography.uiFont,
            fontSize: 16.5,
            fontWeight: FontWeight.w600,
            color: p.ink,
          ),
        ),
        content: Text(
          t.resetReviewBody,
          style: TextStyle(
            fontFamily: AppTypography.uiFont,
            fontSize: 13.5,
            color: p.inkMuted,
            height: 1.5,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(t.cancel, style: TextStyle(color: p.inkMuted)),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(t.resetConfirm),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      ref.read(flashcardReviewsProvider.notifier).resetAll();
      _resetDeck(resources);
    }
  }

  String _intervalCaption(
    ReviewQuality quality,
    FlashcardReviewState? state, {
    required bool isArabic,
    required bool useArabicIndic,
  }) {
    final raw = FlashcardReviewState.formatInterval(
      quality,
      state,
      isArabic: isArabic,
    );
    if (!useArabicIndic) return raw;
    return raw.replaceAllMapped(
      RegExp(r'\d+'),
      (m) => ArabicTextUtils.formatNumber(m[0]!, useArabicIndic: true),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final t = ref.watch(appStringsProvider);
    final useAr = ref.watch(readerSettingsProvider).useArabicNumerals;
    final resourcesAsync = ref.watch(studyResourcesProvider);
    final reviews = ref.watch(flashcardReviewsProvider);

    // Sync initial queue once async SharedPreferences hydration finishes.
    ref.listen<Map<String, FlashcardReviewState>>(
      flashcardReviewsProvider,
      (prev, next) {
        final res = resourcesAsync.valueOrNull;
        if (res != null && _initialized && !_sessionInteracted) {
          final allCards = _buildAllCards(res, _source);
          setState(() {
            _sourceCardCount = allCards.length;
            _queue = _buildQueue(
              allCards,
              next,
              practiceAhead: _practiceAhead,
            );
            _totalInitial = _queue.length;
            _completedCount = 0;
          });
        }
      },
    );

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
                  if (resourcesAsync.hasValue) ...[
                    AgyCircleButton(
                      icon: Icons.shuffle_rounded,
                      tooltip: t.shuffleCards,
                      size: 36,
                      onPressed: () => _resetDeck(
                        resourcesAsync.value!,
                        shuffle: true,
                        practiceAhead: _practiceAhead,
                      ),
                    ),
                    const SizedBox(width: 6),
                    AgyCircleButton(
                      icon: Icons.restart_alt_rounded,
                      tooltip: t.resetReviewTooltip,
                      size: 36,
                      onPressed: () => _confirmReset(resourcesAsync.value!, t),
                    ),
                  ],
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
                  final allCards = _buildAllCards(resources, _source);
                  if (!_initialized) {
                    _sourceCardCount = allCards.length;
                    _queue = _buildQueue(
                      allCards,
                      reviews,
                      practiceAhead: _practiceAhead,
                    );
                    _totalInitial = _queue.length;
                    _initialized = true;
                  }

                  final now = DateTime.now();
                  final dueCount = allCards.where((c) {
                    final st = reviews[c.id];
                    return st == null || st.isDue(now) || st.intervalDays == 0;
                  }).length;
                  final masteredCount = allCards
                      .where((c) => reviews[c.id]?.isMastered ?? false)
                      .length;

                  if (_sourceCardCount == 0 && allCards.isEmpty) {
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
                        _completedCount,
                        useArabicIndic: useAr,
                      ),
                      actionLabel: t.practiceAll,
                      onAction: () => _resetDeck(
                        resources,
                        practiceAhead: true,
                      ),
                    );
                  }

                  final card = _queue.first;
                  final cardState = reviews[card.id];
                  final currentNum =
                      (_completedCount + 1).clamp(1, _totalInitial);
                  final progress = _totalInitial > 0
                      ? (_completedCount / _totalInitial).clamp(0.0, 1.0)
                      : 0.0;

                  return Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 520),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    t.flashcardsSummary(
                                      due: dueCount,
                                      mastered: masteredCount,
                                      useArabicIndic: useAr,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontFamily: AppTypography.uiFont,
                                      fontSize: 11.5,
                                      color: p.inkSubtle,
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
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
                            const SizedBox(height: 20),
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
                                              card.isGlossary
                                                  ? t.grammarTermBadge
                                                  : t.tabHighlights,
                                              style: TextStyle(
                                                fontFamily:
                                                    AppTypography.uiFont,
                                                fontSize: 11,
                                                color: p.inkSubtle,
                                              ),
                                            ),
                                            const SizedBox(height: 14),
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
                            const SizedBox(height: 16),
                            if (_revealed)
                              Row(
                                children: [
                                  _GradeButton(
                                    label: t.reviewAgain,
                                    interval: _intervalCaption(
                                      ReviewQuality.again,
                                      cardState,
                                      isArabic: !t.isEn,
                                      useArabicIndic: useAr,
                                    ),
                                    primary: false,
                                    onPressed: () =>
                                        _gradeCurrent(ReviewQuality.again),
                                  ),
                                  const SizedBox(width: 8),
                                  _GradeButton(
                                    label: t.reviewHard,
                                    interval: _intervalCaption(
                                      ReviewQuality.hard,
                                      cardState,
                                      isArabic: !t.isEn,
                                      useArabicIndic: useAr,
                                    ),
                                    primary: false,
                                    onPressed: () =>
                                        _gradeCurrent(ReviewQuality.hard),
                                  ),
                                  const SizedBox(width: 8),
                                  _GradeButton(
                                    label: t.gotIt,
                                    interval: _intervalCaption(
                                      ReviewQuality.good,
                                      cardState,
                                      isArabic: !t.isEn,
                                      useArabicIndic: useAr,
                                    ),
                                    primary: true,
                                    onPressed: () =>
                                        _gradeCurrent(ReviewQuality.good),
                                  ),
                                  const SizedBox(width: 8),
                                  _GradeButton(
                                    label: t.reviewEasy,
                                    interval: _intervalCaption(
                                      ReviewQuality.easy,
                                      cardState,
                                      isArabic: !t.isEn,
                                      useArabicIndic: useAr,
                                    ),
                                    primary: false,
                                    onPressed: () =>
                                        _gradeCurrent(ReviewQuality.easy),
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

class _GradeButton extends StatelessWidget {
  final String label;
  final String interval;
  final bool primary;
  final VoidCallback onPressed;

  const _GradeButton({
    required this.label,
    required this.interval,
    required this.primary,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final fg = primary ? p.onAccent : p.ink;
    final sub = primary ? p.onAccent.withValues(alpha: 0.72) : p.inkSubtle;
    final child = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            maxLines: 1,
            style: TextStyle(
              fontFamily: AppTypography.uiFont,
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: fg,
            ),
          ),
        ),
        const SizedBox(height: 1),
        Text(
          interval,
          maxLines: 1,
          style: TextStyle(
            fontFamily: AppTypography.uiFont,
            fontSize: 10.5,
            fontWeight: FontWeight.w500,
            color: sub,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );

    const style = ButtonStyle(
      padding: WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: 6, vertical: 8),
      ),
      minimumSize: WidgetStatePropertyAll(Size(0, 50)),
    );

    return Expanded(
      child: primary
          ? FilledButton(style: style, onPressed: onPressed, child: child)
          : OutlinedButton(style: style, onPressed: onPressed, child: child),
    );
  }
}
