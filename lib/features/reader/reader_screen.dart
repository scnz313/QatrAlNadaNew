import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design/app_colors.dart';
import '../../core/design/app_spacing.dart';
import '../../core/design/app_typography.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/utils/arabic_text_utils.dart';
import '../../core/utils/book_content_parser.dart';
import '../../core/widgets/agy_primitives.dart';
import '../../data/book_catalog.dart';
import '../../data/models/book_models.dart';
import '../../state/providers.dart';
import 'widgets/editorial_info_sheet.dart';
import 'widgets/highlight_note_dialog.dart';
import 'widgets/matn_card.dart';
import 'widgets/reader_settings_sheet.dart';
import 'widgets/related_sections_card.dart';

/// Pure Google Antigravity Mobile-style Reader with bilingual Arabic/English UI chrome.
/// Ibn Hishām's Arabic prose and horizontal page flipping always stay authentically RTL.
class ReaderScreen extends ConsumerStatefulWidget {
  final int initialChapterIndex;
  final String? highlightQuery;
  final bool openInMatnOnlyMode;
  final int requestToken;
  final bool embedded;
  final ValueChanged<int>? onChapterChanged;

  const ReaderScreen({
    super.key,
    required this.initialChapterIndex,
    this.highlightQuery,
    this.openInMatnOnlyMode = false,
    this.requestToken = 0,
    this.embedded = false,
    this.onChapterChanged,
  });

  @override
  ConsumerState<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends ConsumerState<ReaderScreen> {
  late PageController _pageController;
  late int _currentIndex;
  bool _chromeVisible = true;
  double _chapterFraction = 0.0;
  String? _activeHighlightQuery;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialChapterIndex;
    _activeHighlightQuery = widget.highlightQuery;
    _pageController = PageController(initialPage: widget.initialChapterIndex);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (widget.openInMatnOnlyMode) {
        ref.read(readerSettingsProvider.notifier).setMatnOnlyMode(true);
      }
      final progress = ref.read(readingProgressProvider);
      final savedFraction = _fractionForChapter(_currentIndex, progress);
      if (savedFraction > 0 && mounted) {
        setState(() => _chapterFraction = savedFraction);
      }
      ref.read(readingProgressProvider.notifier).recordPosition(
            chapterIndex: _currentIndex,
            offset: progress.chapterOffsets[_currentIndex] ?? 0.0,
            fraction: savedFraction,
          );
      ref.read(readingHistoryProvider.notifier).recordVisit(
            _currentIndex,
            progress: savedFraction > 0 ? savedFraction : 0.05,
          );
    });
  }

  double _fractionForChapter(int index, ReadingProgressState progress) {
    if (progress.lastChapterIndex == index) {
      return progress.lastChapterFraction.clamp(0.0, 1.0);
    }
    final history = ref.read(readingHistoryProvider);
    for (final entry in history) {
      if (entry.chapterIndex == index) {
        return entry.progress.clamp(0.0, 1.0);
      }
    }
    return 0.0;
  }

  @override
  void didUpdateWidget(covariant ReaderScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    final chapterChanged =
        oldWidget.initialChapterIndex != widget.initialChapterIndex;
    final tokenChanged = oldWidget.requestToken != widget.requestToken;
    if (chapterChanged || tokenChanged) {
      if (widget.openInMatnOnlyMode && !oldWidget.openInMatnOnlyMode) {
        ref.read(readerSettingsProvider.notifier).setMatnOnlyMode(true);
      } else if (!widget.openInMatnOnlyMode &&
          oldWidget.openInMatnOnlyMode &&
          tokenChanged) {
        ref.read(readerSettingsProvider.notifier).setMatnOnlyMode(false);
      }
      _jumpToChapter(
        widget.initialChapterIndex,
        highlightQuery: widget.highlightQuery,
      );
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _jumpToChapter(int index, {String? highlightQuery}) {
    final chapters = ref.read(chaptersProvider).valueOrNull;
    if (chapters == null || index < 0 || index >= chapters.length) return;
    final progress = ref.read(readingProgressProvider);
    final preservedFraction = _fractionForChapter(index, progress);
    setState(() {
      _currentIndex = index;
      _chapterFraction = preservedFraction;
      _activeHighlightQuery = highlightQuery;
      _chromeVisible = true;
    });
    if (_pageController.hasClients) {
      _pageController.jumpToPage(index);
    }
    ref.read(readingProgressProvider.notifier).recordPosition(
          chapterIndex: index,
          offset: progress.chapterOffsets[index] ?? 0.0,
          fraction: preservedFraction,
        );
    ref.read(readingHistoryProvider.notifier).recordVisit(
          index,
          progress: preservedFraction > 0 ? preservedFraction : 0.05,
        );
    widget.onChapterChanged?.call(index);
  }

  void _handlePageChanged(int index) {
    final progress = ref.read(readingProgressProvider);
    final preservedFraction = _fractionForChapter(index, progress);
    setState(() {
      _currentIndex = index;
      _chapterFraction = preservedFraction;
      _activeHighlightQuery = null;
    });
    ref.read(readingProgressProvider.notifier).recordPosition(
          chapterIndex: index,
          offset: progress.chapterOffsets[index] ?? 0.0,
          fraction: preservedFraction,
        );
    ref.read(readingHistoryProvider.notifier).recordVisit(
          index,
          progress: preservedFraction > 0 ? preservedFraction : 0.05,
        );
    widget.onChapterChanged?.call(index);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final t = ref.watch(appStringsProvider);
    final chaptersAsync = ref.watch(chaptersProvider);
    final settings = ref.watch(readerSettingsProvider);
    final bookmarks = ref.watch(bookmarksProvider);
    final progress = ref.watch(readingProgressProvider);
    final useAr = settings.useArabicNumerals;

    return Scaffold(
      backgroundColor: p.canvas,
      body: chaptersAsync.when(
        loading: () => const AgyLoadingState(),
        error: (_, __) => AgyEmptyState(
          icon: Icons.error_outline_rounded,
          title: t.openChapterErrorTitle,
          message: t.loadBookErrorBody,
          actionLabel: widget.embedded ? null : t.back,
          onAction:
              widget.embedded ? null : () => Navigator.of(context).pop(),
        ),
        data: (chapters) {
          final safeIdx = _currentIndex.clamp(0, chapters.length - 1);
          final chapter = chapters[safeIdx];
          final isBookmarked =
              bookmarks.any((b) => b.chapterIndex == chapter.index);
          final isCompleted = progress.completedChapters.contains(chapter.index);

          return Stack(
            children: [
              // Horizontal RTL PageView (natural Arabic book flipping even in English UI)
              GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: () => setState(() => _chromeVisible = !_chromeVisible),
                child: Directionality(
                  textDirection: TextDirection.rtl,
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: chapters.length,
                    onPageChanged: _handlePageChanged,
                    itemBuilder: (context, idx) => _ChapterPage(
                      chapter: chapters[idx],
                      allChapters: chapters,
                      settings: settings,
                      strings: t,
                      highlightQuery:
                          idx == safeIdx ? _activeHighlightQuery : null,
                      onClearHighlight: () =>
                          setState(() => _activeHighlightQuery = null),
                      onProgressChanged: (offset, fraction) {
                        if (idx == _currentIndex &&
                            mounted &&
                            (_chapterFraction - fraction).abs() > 0.01) {
                          setState(() => _chapterFraction = fraction);
                        }
                      },
                      onNavigateChapter: _jumpToChapter,
                    ),
                  ),
                ),
              ),

              // Minimal top hairline progress bar
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: SafeArea(
                  bottom: false,
                  child: LinearProgressIndicator(
                    value: _chapterFraction.clamp(0.0, 1.0),
                    minHeight: 2,
                    backgroundColor: Colors.transparent,
                    color: p.accent,
                  ),
                ),
              ),

              // Minimal Top Header (`<   Chapter title   ...`)
              AnimatedPositioned(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                top: _chromeVisible ? 0 : -96,
                left: 0,
                right: 0,
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 160),
                  opacity: _chromeVisible ? 1 : 0,
                  child: Container(
                    decoration: BoxDecoration(
                      color: p.canvas,
                      border: Border(
                        bottom: BorderSide(color: p.divider, width: 0.75),
                      ),
                    ),
                    child: SafeArea(
                      bottom: false,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        child: Row(
                          children: [
                            if (!widget.embedded) ...[
                              AgyCircleButton(
                                icon: Icons.arrow_back_rounded,
                                tooltip: t.back,
                                size: 36,
                                onPressed: () {
                                  ScaffoldMessenger.of(context)
                                      .hideCurrentSnackBar();
                                  Navigator.of(context).pop();
                                },
                              ),
                              const SizedBox(width: 12),
                            ],
                            Expanded(
                              child: Text(
                                chapter.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textDirection: TextDirection.rtl,
                                textAlign: Directionality.of(context) ==
                                        TextDirection.ltr
                                    ? TextAlign.left
                                    : TextAlign.right,
                                style: TextStyle(
                                  fontFamily: AppTypography.uiFont,
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w600,
                                  color: p.ink,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            // Overflow Menu (`...`)
                            PopupMenuButton<String>(
                              tooltip: t.options,
                              onSelected: (action) => _handleMenuAction(
                                action,
                                chapter,
                                isBookmarked,
                                t,
                              ),
                              offset: const Offset(0, 44),
                              child: AbsorbPointer(
                                child: AgyCircleButton(
                                  icon: Icons.more_horiz_rounded,
                                  tooltip: t.options,
                                  size: 36,
                                  useTooltip: false,
                                  onPressed: () {},
                                ),
                              ),
                              itemBuilder: (_) => [
                                PopupMenuItem(
                                  value: 'bookmark',
                                  child: _menuRow(
                                    p,
                                    isBookmarked
                                        ? Icons.bookmark_rounded
                                        : Icons.bookmark_outline_rounded,
                                    isBookmarked
                                        ? t.removeBookmark
                                        : t.addBookmark,
                                    color: isBookmarked ? p.dotOrange : p.ink,
                                  ),
                                ),
                                PopupMenuItem(
                                  value: 'matn_only',
                                  child: _menuRow(
                                    p,
                                    Icons.subject_rounded,
                                    settings.matnOnlyMode
                                        ? t.showMatnAndSharh
                                        : t.showMatnOnly,
                                  ),
                                ),
                                PopupMenuItem(
                                  value: 'tashkeel',
                                  child: _menuRow(
                                    p,
                                    Icons.text_format_rounded,
                                    settings.showTashkeel
                                        ? t.hideTashkeel
                                        : t.showTashkeel,
                                  ),
                                ),
                                PopupMenuItem(
                                  value: 'completed',
                                  child: _menuRow(
                                    p,
                                    isCompleted
                                        ? Icons.check_circle_rounded
                                        : Icons.check_circle_outline_rounded,
                                    isCompleted
                                        ? t.unmarkCompleted
                                        : t.markCompleted,
                                    color: isCompleted ? p.dotGreen : p.ink,
                                  ),
                                ),
                                const PopupMenuDivider(),
                                PopupMenuItem(
                                  value: 'display',
                                  child: _menuRow(
                                    p,
                                    Icons.tune_rounded,
                                    t.displayAndFontSettings,
                                  ),
                                ),
                                PopupMenuItem(
                                  value: 'editorial',
                                  child: _menuRow(
                                    p,
                                    Icons.info_outline_rounded,
                                    t.editorialMethod,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // Signature Floating Bottom Pill
              AnimatedPositioned(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                bottom: _chromeVisible ? 0 : -110,
                left: 0,
                right: 0,
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 160),
                  opacity: _chromeVisible ? 1 : 0,
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      16,
                      0,
                      16,
                      MediaQuery.viewPaddingOf(context).bottom + 14,
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 420),
                        child: Container(
                          height: 48,
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          decoration: BoxDecoration(
                            color: p.surfaceElevated,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: p.border, width: 1),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black
                                    .withValues(alpha: p.isDark ? 0.45 : 0.08),
                                blurRadius: 16,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              IconButton(
                                tooltip: t.previousChapter,
                                onPressed: safeIdx > 0
                                    ? () => _jumpToChapter(safeIdx - 1)
                                    : null,
                                icon: Icon(
                                  Icons.arrow_back_rounded,
                                  size: 18,
                                  color: safeIdx > 0 ? p.ink : p.inkSubtle,
                                ),
                              ),
                              Expanded(
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(999),
                                  onTap: () => showReaderSettingsSheet(context),
                                  child: Padding(
                                    padding:
                                        const EdgeInsets.symmetric(vertical: 6),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        AgyStatusDot(
                                          color: isCompleted
                                              ? p.dotGreen
                                              : p.accent,
                                          size: 6,
                                        ),
                                        const SizedBox(width: 7),
                                        Text(
                                          '${ArabicTextUtils.formatNumber(chapter.id, useArabicIndic: useAr)} / ${ArabicTextUtils.formatNumber(chapters.length, useArabicIndic: useAr)}',
                                          style: TextStyle(
                                            fontFamily: AppTypography.uiFont,
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                            color: p.ink,
                                            fontFeatures: const [
                                              FontFeature.tabularFigures(),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          t.formatPercent(
                                            (_chapterFraction * 100).round(),
                                            useArabicIndic: useAr,
                                          ),
                                          style: TextStyle(
                                            fontFamily: AppTypography.uiFont,
                                            fontSize: 12,
                                            color: p.inkMuted,
                                            fontFeatures: const [
                                              FontFeature.tabularFigures(),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              IconButton(
                                tooltip: t.displaySettingsTitle,
                                onPressed: () =>
                                    showReaderSettingsSheet(context),
                                icon: Icon(
                                  Icons.text_fields_rounded,
                                  size: 18,
                                  color: p.ink,
                                ),
                              ),
                              IconButton(
                                tooltip: t.nextChapter,
                                onPressed: safeIdx < chapters.length - 1
                                    ? () => _jumpToChapter(safeIdx + 1)
                                    : null,
                                icon: Icon(
                                  Icons.arrow_forward_rounded,
                                  size: 18,
                                  color: safeIdx < chapters.length - 1
                                      ? p.ink
                                      : p.inkSubtle,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _menuRow(AgyPalette p, IconData icon, String label, {Color? color}) {
    return Row(
      children: [
        Icon(icon, size: 18, color: color ?? p.inkMuted),
        const SizedBox(width: 10),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: AppTypography.uiFont,
              fontSize: 13.5,
              color: p.ink,
            ),
          ),
        ),
      ],
    );
  }

  void _handleMenuAction(
    String action,
    BookChapter chapter,
    bool isBookmarked,
    AppStrings t,
  ) {
    switch (action) {
      case 'bookmark':
        final snippet = chapter.paragraphs.isNotEmpty
            ? chapter.paragraphs.first.split(' ').take(18).join(' ')
            : chapter.title;
        ref.read(bookmarksProvider.notifier).toggleBookmark(
              chapterIndex: chapter.index,
              snippet: snippet,
            );
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isBookmarked ? t.bookmarkRemoved : t.bookmarkAdded,
            ),
          ),
        );
        break;
      case 'matn_only':
        ref.read(readerSettingsProvider.notifier).toggleMatnOnlyMode();
        break;
      case 'tashkeel':
        ref.read(readerSettingsProvider.notifier).toggleTashkeel();
        break;
      case 'completed':
        ref
            .read(readingProgressProvider.notifier)
            .toggleChapterCompleted(chapter.index);
        break;
      case 'display':
        showReaderSettingsSheet(context);
        break;
      case 'editorial':
        showEditorialInfoSheet(context);
        break;
    }
  }
}

class _ChapterPage extends ConsumerStatefulWidget {
  final BookChapter chapter;
  final List<BookChapter> allChapters;
  final ReaderSettings settings;
  final AppStrings strings;
  final String? highlightQuery;
  final VoidCallback onClearHighlight;
  final void Function(double offset, double fraction) onProgressChanged;
  final ValueChanged<int> onNavigateChapter;

  const _ChapterPage({
    required this.chapter,
    required this.allChapters,
    required this.settings,
    required this.strings,
    this.highlightQuery,
    required this.onClearHighlight,
    required this.onProgressChanged,
    required this.onNavigateChapter,
  });

  @override
  ConsumerState<_ChapterPage> createState() => _ChapterPageState();
}

class _ChapterPageState extends ConsumerState<_ChapterPage> {
  final ScrollController _scrollController = ScrollController();
  Timer? _persistDebounce;
  bool _restored = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_handleScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) => _restoreOffset());
  }

  void _restoreOffset() {
    if (_restored || !mounted || !_scrollController.hasClients) return;
    _restored = true;
    final savedOffset =
        ref.read(readingProgressProvider).chapterOffsets[widget.chapter.index];
    if (savedOffset != null && savedOffset > 20) {
      final max = _scrollController.position.maxScrollExtent;
      if (max > 0) {
        final target = savedOffset.clamp(0.0, max);
        _scrollController.jumpTo(target);
        widget.onProgressChanged(target, target / max);
      }
    }
  }

  void _handleScroll() {
    if (!_scrollController.hasClients) return;
    final max = _scrollController.position.maxScrollExtent;
    final offset = _scrollController.offset.clamp(0.0, max > 0 ? max : 0.0);
    final fraction = max <= 0 ? 1.0 : (offset / max).clamp(0.0, 1.0);
    widget.onProgressChanged(offset, fraction);

    _persistDebounce?.cancel();
    _persistDebounce = Timer(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      ref.read(readingProgressProvider.notifier).recordPosition(
            chapterIndex: widget.chapter.index,
            offset: offset,
            fraction: fraction,
          );
      ref
          .read(readingHistoryProvider.notifier)
          .recordVisit(widget.chapter.index, progress: fraction);
    });
  }

  @override
  void dispose() {
    _persistDebounce?.cancel();
    _scrollController.removeListener(_handleScroll);
    _scrollController.dispose();
    super.dispose();
  }

  String _displayText(String raw) {
    return widget.settings.showTashkeel
        ? raw
        : ArabicTextUtils.stripTashkeel(raw);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = widget.settings;
    final t = widget.strings;
    final ch = widget.chapter;
    final part = BookCatalog.partForChapterId(ch.id);
    final highlights = ref.watch(highlightsProvider);
    final isCompleted =
        ref.watch(readingProgressProvider).completedChapters.contains(ch.index);
    final useAr = s.useArabicNumerals;

    final matnParas = ch.matnParagraphs;
    final sharhParas = ch.sharhParagraphs;
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;

    return SelectionArea(
      child: Scrollbar(
        controller: _scrollController,
        child: SingleChildScrollView(
          controller: _scrollController,
          padding: EdgeInsets.fromLTRB(
            s.horizontalMargin,
            MediaQuery.viewPaddingOf(context).top + 68,
            s.horizontalMargin,
            bottomInset + 96,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppSpacing.maxReaderContentWidth,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Directionality(
                    textDirection: t.lang.textDirection,
                    child: Text(
                      '${t.partTitle(part)}  ·  ${t.formatReadingTime(ch.wordCount, useArabicIndic: useAr)}',
                      style: TextStyle(
                        fontFamily: AppTypography.uiFont,
                        fontSize: 12,
                        color: p.inkSubtle,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    ch.title,
                    textDirection: TextDirection.rtl,
                    style: AppTypography.classicalHeading(
                      fontSize: (s.fontSize + 7).clamp(24, 36),
                      color: p.ink,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Divider(color: p.divider, height: 1),
                  const SizedBox(height: 22),

                  if (widget.highlightQuery != null &&
                      widget.highlightQuery!.isNotEmpty) ...[
                    SelectionContainer.disabled(
                      child: Directionality(
                        textDirection: t.lang.textDirection,
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 18),
                          padding: const EdgeInsetsDirectional.fromSTEB(
                            12,
                            6,
                            6,
                            6,
                          ),
                          decoration: BoxDecoration(
                            color: p.accentSoft,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: p.accent.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  t.highlightingResultsFor(
                                    widget.highlightQuery!,
                                  ),
                                  style: TextStyle(
                                    fontFamily: AppTypography.uiFont,
                                    fontSize: 12.5,
                                    color: p.ink,
                                  ),
                                ),
                              ),
                              IconButton(
                                constraints: const BoxConstraints(
                                  minWidth: 36,
                                  minHeight: 36,
                                ),
                                padding: EdgeInsets.zero,
                                tooltip: t.clear,
                                onPressed: widget.onClearHighlight,
                                icon: Icon(
                                  Icons.close_rounded,
                                  size: 18,
                                  color: p.inkMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],

                  if (matnParas.isNotEmpty)
                    MatnCard(
                      highlighted: s.highlightMatn,
                      label: t.matnLabel,
                      children: [
                        for (int i = 0; i < matnParas.length; i++)
                          _buildParagraph(
                            context: context,
                            paragraphIndex: i,
                            rawText: matnParas[i],
                            isMatn: true,
                            strings: t,
                            highlightEntry: highlights
                                .cast<HighlightEntry?>()
                                .firstWhere(
                                  (h) =>
                                      h?.chapterIndex == ch.index &&
                                      h?.paragraphIndex == i,
                                  orElse: () => null,
                                ),
                          ),
                      ],
                    ),

                  if (s.matnOnlyMode && matnParas.isEmpty)
                    Directionality(
                      textDirection: t.lang.textDirection,
                      child: Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: p.surface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: p.border),
                        ),
                        child: Column(
                          children: [
                            Text(
                              t.noStandaloneMatn,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: AppTypography.uiFont,
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: p.ink,
                              ),
                            ),
                            const SizedBox(height: 12),
                            OutlinedButton(
                              onPressed: () => ref
                                  .read(readerSettingsProvider.notifier)
                                  .toggleMatnOnlyMode(),
                              child: Text(t.showFullSharh),
                            ),
                          ],
                        ),
                      ),
                    ),

                  if (!s.matnOnlyMode && sharhParas.isNotEmpty) ...[
                    if (matnParas.isNotEmpty && s.highlightMatn)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Directionality(
                          textDirection: t.lang.textDirection,
                          child: Text(
                            t.sharhLabel,
                            style: TextStyle(
                              fontFamily: AppTypography.uiFont,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: p.inkSubtle,
                            ),
                          ),
                        ),
                      ),
                    for (int j = 0; j < sharhParas.length; j++)
                      _buildParagraph(
                        context: context,
                        paragraphIndex: matnParas.length + j,
                        rawText: sharhParas[j],
                        isMatn: false,
                        strings: t,
                        highlightEntry: highlights
                            .cast<HighlightEntry?>()
                            .firstWhere(
                              (h) =>
                                  h?.chapterIndex == ch.index &&
                                  h?.paragraphIndex == matnParas.length + j,
                              orElse: () => null,
                            ),
                      ),
                  ],

                  SelectionContainer.disabled(
                    child: Directionality(
                      textDirection: t.lang.textDirection,
                      child: RelatedSectionsCard(
                        currentChapter: ch,
                        allChapters: widget.allChapters,
                        isCompleted: isCompleted,
                        useArabicDigits: useAr,
                        onToggleCompleted: () => ref
                            .read(readingProgressProvider.notifier)
                            .toggleChapterCompleted(ch.index),
                        onNavigateChapter: widget.onNavigateChapter,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildParagraph({
    required BuildContext context,
    required int paragraphIndex,
    required String rawText,
    required bool isMatn,
    required AppStrings strings,
    required HighlightEntry? highlightEntry,
  }) {
    final p = context.palette;
    final s = widget.settings;
    final display = _displayText(rawText);
    final isVerseLike = !isMatn && BookContentParser.isShortQuoteOrVerse(rawText);

    final baseStyle = AppTypography.readingBody(
      fontFamily: s.fontFamily,
      fontSize: isMatn ? s.fontSize + 0.5 : s.fontSize,
      lineHeight: s.lineHeight,
      color: p.ink,
      fontWeight: isMatn && s.highlightMatn ? FontWeight.w700 : FontWeight.w400,
    );

    final textAlign = isVerseLike
        ? TextAlign.center
        : (s.justifyText ? TextAlign.justify : TextAlign.right);

    final Widget textWidget =
        (widget.highlightQuery != null && widget.highlightQuery!.isNotEmpty)
            ? Text.rich(
                TextSpan(
                  children: ArabicTextUtils.buildHighlightedSpans(
                    text: display,
                    query: widget.highlightQuery!,
                    baseStyle: baseStyle,
                    highlightStyle: baseStyle.copyWith(
                      backgroundColor: p.searchMatchBg,
                      color: p.searchMatchInk,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                textAlign: textAlign,
              )
            : Text(display, style: baseStyle, textAlign: textAlign);

    return Padding(
      padding: EdgeInsets.only(bottom: isMatn ? 8 : 18),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onLongPress: () => _openAnnotationSheet(
          paragraphIndex,
          rawText,
          highlightEntry,
          strings,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: highlightEntry != null || isVerseLike
                  ? const EdgeInsets.symmetric(horizontal: 12, vertical: 8)
                  : EdgeInsets.zero,
              decoration: BoxDecoration(
                color: highlightEntry != null
                    ? p.highlightColorFor(highlightEntry.colorToken)
                    : isVerseLike
                        ? p.surface
                        : null,
                borderRadius: BorderRadius.circular(10),
              ),
              child: textWidget,
            ),
            if (highlightEntry?.note != null &&
                highlightEntry!.note!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Directionality(
                  textDirection: strings.lang.textDirection,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () => _openAnnotationSheet(
                      paragraphIndex,
                      rawText,
                      highlightEntry,
                      strings,
                    ),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: p.surfaceElevated,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: p.border, width: 0.8),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: AgyStatusDot(
                              color: p.highlightSwatchFor(
                                highlightEntry.colorToken,
                              ),
                              size: 6,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              highlightEntry.note!,
                              style: TextStyle(
                                fontFamily: AppTypography.uiFont,
                                fontSize: 12.5,
                                color: p.inkMuted,
                                height: 1.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _openAnnotationSheet(
    int paragraphIndex,
    String rawText,
    HighlightEntry? existing,
    AppStrings strings,
  ) {
    HapticFeedback.selectionClick();
    showParagraphActionSheet(
      context: context,
      chapter: widget.chapter,
      paragraphIndex: paragraphIndex,
      paragraphText: rawText,
      existing: existing,
      onSave: (colorToken, note) {
        ref.read(highlightsProvider.notifier).saveHighlight(
              chapterIndex: widget.chapter.index,
              paragraphIndex: paragraphIndex,
              text: rawText,
              colorToken: colorToken,
              note: note,
            );
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(strings.highlightSaved)),
        );
      },
      onDelete: existing != null
          ? () {
              ref.read(highlightsProvider.notifier).deleteById(existing.id);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(strings.highlightRemoved)),
              );
            }
          : null,
    );
  }
}
