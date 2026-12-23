import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design/app_colors.dart';
import '../../core/design/app_spacing.dart';
import '../../core/design/app_typography.dart';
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

/// Pure Google Antigravity Mobile-style Reader (`dashboard.jpg` right / `hero.jpg` / `fold.jpg`):
/// - Minimal header: circular back button, single truncated title, circular `...` menu button
/// - Uninterrupted obsidian/white reading canvas with quiet 2.5px Matn rule
/// - Floating bottom pill dock (`Prev · 3/90 · 57% · Next · Aa`) instead of bulky bar
/// - Supports embedded mode for side-by-side tablet/foldable split views!
class ReaderScreen extends ConsumerStatefulWidget {
  final int initialChapterIndex;
  final String? highlightQuery;
  final bool openInMatnOnlyMode;
  final bool embedded;
  final ValueChanged<int>? onChapterChanged;

  const ReaderScreen({
    super.key,
    required this.initialChapterIndex,
    this.highlightQuery,
    this.openInMatnOnlyMode = false,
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
        final s = ref.read(readerSettingsProvider);
        if (!s.matnOnlyMode) {
          ref.read(readerSettingsProvider.notifier).toggleMatnOnlyMode();
        }
      }
      final savedOffsets = ref.read(readingProgressProvider).chapterOffsets;
      final savedFraction =
          ref.read(readingProgressProvider).lastChapterIndex == _currentIndex
              ? ref.read(readingProgressProvider).lastChapterFraction
              : 0.0;
      ref.read(readingProgressProvider.notifier).recordPosition(
            chapterIndex: _currentIndex,
            offset: savedOffsets[_currentIndex] ?? 0.0,
            fraction: savedFraction,
          );
      ref.read(readingHistoryProvider.notifier).recordVisit(
            _currentIndex,
            progress: savedFraction > 0 ? savedFraction : 0.05,
          );
    });
  }

  @override
  void didUpdateWidget(covariant ReaderScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialChapterIndex != widget.initialChapterIndex &&
        widget.initialChapterIndex != _currentIndex) {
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
    setState(() {
      _currentIndex = index;
      _chapterFraction = 0.0;
      _activeHighlightQuery = highlightQuery;
      _chromeVisible = true;
    });
    if (_pageController.hasClients) {
      _pageController.jumpToPage(index);
    }
    final savedOffsets = ref.read(readingProgressProvider).chapterOffsets;
    ref.read(readingProgressProvider.notifier).recordPosition(
          chapterIndex: index,
          offset: savedOffsets[index] ?? 0.0,
          fraction: 0.0,
        );
    ref.read(readingHistoryProvider.notifier).recordVisit(index);
    widget.onChapterChanged?.call(index);
  }

  void _handlePageChanged(int index) {
    setState(() {
      _currentIndex = index;
      _chapterFraction = 0.0;
      _activeHighlightQuery = null;
    });
    final offsets = ref.read(readingProgressProvider).chapterOffsets;
    ref.read(readingProgressProvider.notifier).recordPosition(
          chapterIndex: index,
          offset: offsets[index] ?? 0.0,
          fraction: 0.0,
        );
    ref.read(readingHistoryProvider.notifier).recordVisit(index);
    widget.onChapterChanged?.call(index);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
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
          title: 'تعذّر فتح الفصل',
          message: 'يرجى المحاولة مجدداً.',
          actionLabel: widget.embedded ? null : 'رجوع',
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
              // Horizontal RTL PageView (natural Arabic book flipping)
              GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: () => setState(() => _chromeVisible = !_chromeVisible),
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: chapters.length,
                  onPageChanged: _handlePageChanged,
                  itemBuilder: (context, idx) => _ChapterPage(
                    chapter: chapters[idx],
                    allChapters: chapters,
                    settings: settings,
                    highlightQuery:
                        idx == safeIdx ? _activeHighlightQuery : null,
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

              // Minimal Top Header (`<   Chapter title   ...` from `dashboard.jpg` right!)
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
                                tooltip: 'رجوع',
                                size: 36,
                                onPressed: () => Navigator.of(context).pop(),
                              ),
                              const SizedBox(width: 12),
                            ],
                            Expanded(
                              child: Text(
                                chapter.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontFamily: AppTypography.uiFont,
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w600,
                                  color: p.ink,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            // Overflow Menu (`...`) matching `dashboard.jpg` right popover
                            PopupMenuButton<String>(
                              tooltip: 'خيارات',
                              onSelected: (action) => _handleMenuAction(
                                action,
                                chapter,
                                isBookmarked,
                              ),
                              offset: const Offset(0, 44),
                              child: AbsorbPointer(
                                child: AgyCircleButton(
                                  icon: Icons.more_horiz_rounded,
                                  tooltip: 'خيارات',
                                  size: 36,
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
                                        ? 'إزالة العلامة المرجعية'
                                        : 'حفظ علامة مرجعية',
                                    color: isBookmarked ? p.dotOrange : p.ink,
                                  ),
                                ),
                                PopupMenuItem(
                                  value: 'matn_only',
                                  child: _menuRow(
                                    p,
                                    Icons.subject_rounded,
                                    settings.matnOnlyMode
                                        ? 'عرض المتن والشرح'
                                        : 'عرض المتن فقط',
                                  ),
                                ),
                                PopupMenuItem(
                                  value: 'tashkeel',
                                  child: _menuRow(
                                    p,
                                    Icons.text_format_rounded,
                                    settings.showTashkeel
                                        ? 'إخفاء التشكيل'
                                        : 'إظهار التشكيل',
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
                                        ? 'إلغاء علامة «مقروء»'
                                        : 'وضع علامة «مقروء»',
                                    color: isCompleted ? p.dotGreen : p.ink,
                                  ),
                                ),
                                const PopupMenuDivider(),
                                PopupMenuItem(
                                  value: 'display',
                                  child: _menuRow(
                                    p,
                                    Icons.tune_rounded,
                                    'إعدادات العرض والخط',
                                  ),
                                ),
                                PopupMenuItem(
                                  value: 'editorial',
                                  child: _menuRow(
                                    p,
                                    Icons.info_outline_rounded,
                                    'منهج عرض النص',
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

              // Signature Floating Bottom Pill (`fold.jpg` right `4/4 steps` pill)
              AnimatedPositioned(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                bottom: _chromeVisible ? 0 : -110,
                left: 0,
                right: 0,
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 160),
                  opacity: _chromeVisible ? 1 : 0,
                  child: SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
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
                                  tooltip: 'الفصل السابق',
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
                                    onTap: () =>
                                        showReaderSettingsSheet(context),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 6),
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
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            '${ArabicTextUtils.formatNumber((_chapterFraction * 100).round(), useArabicIndic: useAr)}٪',
                                            style: TextStyle(
                                              fontFamily: AppTypography.uiFont,
                                              fontSize: 12,
                                              color: p.inkMuted,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'إعدادات العرض',
                                  onPressed: () =>
                                      showReaderSettingsSheet(context),
                                  icon: Icon(
                                    Icons.text_fields_rounded,
                                    size: 18,
                                    color: p.ink,
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'الفصل التالي',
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
        Text(
          label,
          style: TextStyle(
            fontFamily: AppTypography.uiFont,
            fontSize: 13.5,
            color: p.ink,
          ),
        ),
      ],
    );
  }

  void _handleMenuAction(
    String action,
    BookChapter chapter,
    bool isBookmarked,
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
              isBookmarked ? 'أُزيلت العلامة المرجعية' : 'حُفظ في العلامات',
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
  final String? highlightQuery;
  final void Function(double offset, double fraction) onProgressChanged;
  final ValueChanged<int> onNavigateChapter;

  const _ChapterPage({
    required this.chapter,
    required this.allChapters,
    required this.settings,
    this.highlightQuery,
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
    final ch = widget.chapter;
    final part = BookCatalog.partForChapterId(ch.id);
    final highlights = ref.watch(highlightsProvider);
    final isCompleted =
        ref.watch(readingProgressProvider).completedChapters.contains(ch.index);
    final useAr = s.useArabicNumerals;

    final matnParas = ch.matnParagraphs;
    final sharhParas = ch.sharhParagraphs;

    return SelectionArea(
      child: SingleChildScrollView(
        controller: _scrollController,
        padding: EdgeInsets.fromLTRB(
          s.horizontalMargin,
          78,
          s.horizontalMargin,
          96,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppSpacing.maxReaderContentWidth,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  '${part.title}  ·  ${ArabicTextUtils.formatReadingTime(ch.wordCount, useArabicIndic: useAr)}',
                  style: TextStyle(
                    fontFamily: AppTypography.uiFont,
                    fontSize: 12,
                    color: p.inkSubtle,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  ch.title,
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
                  Container(
                    margin: const EdgeInsets.only(bottom: 18),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: p.accentSoft,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: p.accent.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Text(
                      'تم تمييز نتائج البحث عن «${widget.highlightQuery}»',
                      style: TextStyle(
                        fontFamily: AppTypography.uiFont,
                        fontSize: 12.5,
                        color: p.ink,
                      ),
                    ),
                  ),
                ],

                if (matnParas.isNotEmpty)
                  MatnCard(
                    highlighted: s.highlightMatn,
                    children: [
                      for (int i = 0; i < matnParas.length; i++)
                        _buildParagraph(
                          context: context,
                          paragraphIndex: i,
                          rawText: matnParas[i],
                          isMatn: true,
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
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: p.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: p.border),
                    ),
                    child: Column(
                      children: [
                        Text(
                          'هذا الفصل يتابع الشرح دون متنٍ مستقل في أوله',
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
                          child: const Text('عرض الشرح الكامل'),
                        ),
                      ],
                    ),
                  ),

                if (!s.matnOnlyMode && sharhParas.isNotEmpty) ...[
                  if (matnParas.isNotEmpty && s.highlightMatn)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Text(
                        'الشرح',
                        style: TextStyle(
                          fontFamily: AppTypography.uiFont,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: p.inkSubtle,
                        ),
                      ),
                    ),
                  for (int j = 0; j < sharhParas.length; j++)
                    _buildParagraph(
                      context: context,
                      paragraphIndex: matnParas.length + j,
                      rawText: sharhParas[j],
                      isMatn: false,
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

                RelatedSectionsCard(
                  currentChapter: ch,
                  allChapters: widget.allChapters,
                  isCompleted: isCompleted,
                  useArabicDigits: useAr,
                  onToggleCompleted: () => ref
                      .read(readingProgressProvider.notifier)
                      .toggleChapterCompleted(ch.index),
                  onNavigateChapter: widget.onNavigateChapter,
                ),
              ],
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
        onLongPress: () => _openAnnotationSheet(
          paragraphIndex,
          rawText,
          highlightEntry,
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
                child: InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () => _openAnnotationSheet(
                    paragraphIndex,
                    rawText,
                    highlightEntry,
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
          ],
        ),
      ),
    );
  }

  void _openAnnotationSheet(
    int paragraphIndex,
    String rawText,
    HighlightEntry? existing,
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
          const SnackBar(content: Text('حُفظ التظليل والملاحظة')),
        );
      },
      onDelete: existing != null
          ? () {
              ref.read(highlightsProvider.notifier).deleteById(existing.id);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('أُزيل التظليل')),
              );
            }
          : null,
    );
  }
}
