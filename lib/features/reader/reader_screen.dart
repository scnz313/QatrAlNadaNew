import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design/app_colors.dart';
import '../../core/design/app_spacing.dart';
import '../../core/design/app_typography.dart';
import '../../core/utils/arabic_text_utils.dart';
import '../../core/utils/book_content_parser.dart';
import '../../core/widgets/app_empty_state.dart';
import '../../core/widgets/islamic_ornaments.dart';
import '../../data/book_catalog.dart';
import '../../data/models/book_models.dart';
import '../../state/providers.dart';
import '../chapters/toc_sheet_and_screen.dart';
import 'widgets/editorial_info_sheet.dart';
import 'widgets/highlight_note_dialog.dart';
import 'widgets/matn_card.dart';
import 'widgets/reader_settings_sheet.dart';
import 'widgets/related_sections_card.dart';

/// The centerpiece immersive Arabic reading experience of Qatr al-Nada v3.0.
///
/// Features:
/// - True RTL horizontal page-turning across all 90 chapters via [PageView]
/// - Tap-to-toggle distraction-free reading chrome
/// - Live top hairline progress bar & automatic position restoration
/// - Verified Bulaq-inspired rubricated [MatnCard] distinction + Matn-only revision mode
/// - Optional tashkeel toggle, 4 themes, 4 bundled offline Arabic fonts, margins & spacing
/// - Long-press / tap margin action for highlighting (3 ink tones), notes, & copy with citation
/// - Optional shaping-safe search-query word highlighting when opened from Search
class ReaderScreen extends ConsumerStatefulWidget {
  final int initialChapterIndex;
  final String? highlightQuery;
  final bool openInMatnOnlyMode;

  const ReaderScreen({
    super.key,
    required this.initialChapterIndex,
    this.highlightQuery,
    this.openInMatnOnlyMode = false,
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
      final savedFraction = ref.read(readingProgressProvider).lastChapterIndex ==
              _currentIndex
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
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _jumpToChapter(int index) {
    final chapters = ref.read(chaptersProvider).valueOrNull;
    if (chapters == null || index < 0 || index >= chapters.length) return;
    setState(() {
      _currentIndex = index;
      _chapterFraction = 0.0;
      _activeHighlightQuery = null;
      _chromeVisible = true;
    });
    _pageController.jumpToPage(index);
    final savedOffsets = ref.read(readingProgressProvider).chapterOffsets;
    ref.read(readingProgressProvider.notifier).recordPosition(
          chapterIndex: index,
          offset: savedOffsets[index] ?? 0.0,
          fraction: 0.0,
        );
    ref.read(readingHistoryProvider.notifier).recordVisit(index);
  }

  void _handlePageChanged(int index) {
    setState(() {
      _currentIndex = index;
      _chapterFraction = 0.0;
      _activeHighlightQuery = null;
    });
    ref.read(readingHistoryProvider.notifier).recordVisit(index);
    final offsets = ref.read(readingProgressProvider).chapterOffsets;
    ref.read(readingProgressProvider.notifier).recordPosition(
          chapterIndex: index,
          offset: offsets[index] ?? 0.0,
          fraction: 0.0,
        );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final chaptersAsync = ref.watch(chaptersProvider);
    final settings = ref.watch(readerSettingsProvider);
    final bookmarks = ref.watch(bookmarksProvider);
    final useAr = settings.useArabicNumerals;

    return Scaffold(
      backgroundColor: p.canvas,
      body: chaptersAsync.when(
        loading: () => const AppLoadingState(),
        error: (_, __) => AppEmptyState(
          icon: Icons.error_outline_rounded,
          title: 'تعذّر فتح الفصل',
          message: 'يرجى العودة والمحاولة مجدداً.',
          actionLabel: 'رجوع',
          onAction: () => Navigator.of(context).pop(),
        ),
        data: (chapters) {
          final safeIdx = _currentIndex.clamp(0, chapters.length - 1);
          final chapter = chapters[safeIdx];
          final part = BookCatalog.partForChapterId(chapter.id);
          final isBookmarked =
              bookmarks.any((b) => b.chapterIndex == chapter.index);

          return PaperTextureBackground(
            enabled: settings.showPaperTexture,
            child: Stack(
              children: [
                // Horizontal RTL PageView for physical Arabic book feel
                GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onTap: () => setState(() => _chromeVisible = !_chromeVisible),
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: chapters.length,
                    onPageChanged: _handlePageChanged,
                    itemBuilder: (context, idx) {
                      return _ChapterPage(
                        chapter: chapters[idx],
                        allChapters: chapters,
                        settings: settings,
                        highlightQuery:
                            idx == safeIdx ? _activeHighlightQuery : null,
                        onProgressChanged: (offset, fraction) {
                          if (idx == _currentIndex && mounted) {
                            if ((_chapterFraction - fraction).abs() > 0.01) {
                              setState(() => _chapterFraction = fraction);
                            }
                          }
                        },
                        onNavigateChapter: _jumpToChapter,
                        onToggleChrome: () =>
                            setState(() => _chromeVisible = !_chromeVisible),
                      );
                    },
                  ),
                ),

                // Top hairline reading progress indicator (always subtly visible)
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: SafeArea(
                    bottom: false,
                    child: LinearProgressIndicator(
                      value: _chapterFraction.clamp(0.0, 1.0),
                      minHeight: 2.5,
                      backgroundColor: Colors.transparent,
                      color: p.brassAccent.withValues(alpha: 0.85),
                    ),
                  ),
                ),

                // Floating Top App Bar (slides cleanly away in distraction-free mode)
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 240),
                  curve: Curves.easeOutCubic,
                  top: _chromeVisible ? 0 : -110,
                  left: 0,
                  right: 0,
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 180),
                    opacity: _chromeVisible ? 1 : 0,
                    child: Container(
                      decoration: BoxDecoration(
                        color: p.surfaceElevated,
                        border: Border(
                          bottom: BorderSide(color: p.hairline, width: 1),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: p.isDark ? 0.28 : 0.05),
                            blurRadius: 10,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: SafeArea(
                        bottom: false,
                        child: SizedBox(
                          height: 58,
                          child: Row(
                            children: [
                              IconButton(
                                tooltip: 'رجوع',
                                onPressed: () => Navigator.of(context).pop(),
                                icon: const Icon(Icons.arrow_back_rounded),
                              ),
                              Expanded(
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(10),
                                  onTap: () => showTableOfContentsSheet(
                                    context: context,
                                    currentChapterIndex: safeIdx,
                                    onSelectChapter: _jumpToChapter,
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                      vertical: 6,
                                    ),
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          chapter.title,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontFamily: AppTypography
                                                .classicReadingFont,
                                            fontSize: 16.5,
                                            fontWeight: FontWeight.w700,
                                            color: p.ink,
                                          ),
                                        ),
                                        Text(
                                          part.title,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontFamily: AppTypography.uiFont,
                                            fontSize: 11,
                                            color: p.inkSubtle,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              IconButton(
                                tooltip: isBookmarked
                                    ? 'إزالة العلامة المرجعية'
                                    : 'حفظ علامة مرجعية',
                                onPressed: () {
                                  final snippet = chapter.paragraphs.isNotEmpty
                                      ? chapter.paragraphs.first
                                          .split(' ')
                                          .take(18)
                                          .join(' ')
                                      : chapter.title;
                                  ref
                                      .read(bookmarksProvider.notifier)
                                      .toggleBookmark(
                                        chapterIndex: chapter.index,
                                        snippet: snippet,
                                      );
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        isBookmarked
                                            ? 'أُزيلت العلامة المرجعية'
                                            : 'حُفظ الفصل في العلامات المرجعية',
                                      ),
                                    ),
                                  );
                                },
                                icon: Icon(
                                  isBookmarked
                                      ? Icons.bookmark_rounded
                                      : Icons.bookmark_outline_rounded,
                                  color: isBookmarked ? p.brassAccent : p.ink,
                                ),
                              ),
                              IconButton(
                                tooltip: 'عن النص والتوثيق',
                                onPressed: () =>
                                    showEditorialInfoSheet(context),
                                icon: Icon(
                                  Icons.info_outline_rounded,
                                  color: p.inkMuted,
                                  size: 21,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                // Floating Bottom Reader Dock
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 240),
                  curve: Curves.easeOutCubic,
                  bottom: _chromeVisible ? 0 : -110,
                  left: 0,
                  right: 0,
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 180),
                    opacity: _chromeVisible ? 1 : 0,
                    child: Container(
                      decoration: BoxDecoration(
                        color: p.surfaceElevated,
                        border: Border(
                          top: BorderSide(color: p.hairline, width: 1),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: p.isDark ? 0.32 : 0.06),
                            blurRadius: 12,
                            offset: const Offset(0, -2),
                          ),
                        ],
                      ),
                      child: SafeArea(
                        top: false,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 6,
                          ),
                          child: Row(
                            children: [
                              _DockButton(
                                icon: Icons.format_list_bulleted_rounded,
                                label: 'الفهرس',
                                onTap: () => showTableOfContentsSheet(
                                  context: context,
                                  currentChapterIndex: safeIdx,
                                  onSelectChapter: _jumpToChapter,
                                ),
                              ),
                              _DockButton(
                                icon: Icons.auto_awesome_mosaic_outlined,
                                label: settings.matnOnlyMode
                                    ? 'المتن والشرح'
                                    : 'المتن فقط',
                                active: settings.matnOnlyMode,
                                onTap: () => ref
                                    .read(readerSettingsProvider.notifier)
                                    .toggleMatnOnlyMode(),
                              ),
                              Expanded(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      '${ArabicTextUtils.formatNumber(chapter.id, useArabicIndic: useAr)} / ${ArabicTextUtils.formatNumber(chapters.length, useArabicIndic: useAr)}',
                                      style: TextStyle(
                                        fontFamily: AppTypography.uiFont,
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                        color: p.dewInk,
                                      ),
                                    ),
                                    Text(
                                      '${ArabicTextUtils.formatNumber((_chapterFraction * 100).round(), useArabicIndic: useAr)}٪',
                                      style: TextStyle(
                                        fontFamily: AppTypography.uiFont,
                                        fontSize: 10.5,
                                        color: p.inkSubtle,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              _DockButton(
                                icon: Icons.text_fields_rounded,
                                label: 'الخط',
                                onTap: () => showReaderSettingsSheet(context),
                              ),
                              _DockButton(
                                icon: Icons.fullscreen_rounded,
                                label: 'تركيز',
                                onTap: () =>
                                    setState(() => _chromeVisible = false),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                // Subtle restore hint pill when chrome is hidden
                if (!_chromeVisible)
                  Positioned(
                    bottom: 18,
                    left: 0,
                    right: 0,
                    child: SafeArea(
                      child: Center(
                        child: Material(
                          color: p.surfaceElevated.withValues(alpha: 0.85),
                          borderRadius: BorderRadius.circular(999),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(999),
                            onTap: () => setState(() => _chromeVisible = true),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(color: p.hairline),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.menu_open_rounded,
                                    size: 16,
                                    color: p.dewInk,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'إظهار الشريط · ${ArabicTextUtils.formatNumber(chapter.id, useArabicIndic: useAr)}/${ArabicTextUtils.formatNumber(chapters.length, useArabicIndic: useAr)}',
                                    style: TextStyle(
                                      fontFamily: AppTypography.uiFont,
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                      color: p.inkMuted,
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
            ),
          );
        },
      ),
    );
  }
}

class _DockButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _DockButton({
    required this.icon,
    required this.label,
    this.active = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final fg = active ? p.dewInk : p.inkMuted;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: active ? p.dewWash : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 20, color: fg),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontFamily: AppTypography.uiFont,
                fontSize: 10.5,
                fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                color: fg,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChapterPage extends ConsumerStatefulWidget {
  final BookChapter chapter;
  final List<BookChapter> allChapters;
  final ReaderSettings settings;
  final String? highlightQuery;
  final void Function(double offset, double fraction) onProgressChanged;
  final ValueChanged<int> onNavigateChapter;
  final VoidCallback onToggleChrome;

  const _ChapterPage({
    required this.chapter,
    required this.allChapters,
    required this.settings,
    this.highlightQuery,
    required this.onProgressChanged,
    required this.onNavigateChapter,
    required this.onToggleChrome,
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
          90, // Clear top floating bar comfortably
          s.horizontalMargin,
          104, // Clear bottom floating dock comfortably
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppSpacing.maxReaderContentWidth,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Authentic Classical Chapter Header
                Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: p.brassWash,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: p.brassAccent.withValues(alpha: 0.4),
                      ),
                    ),
                    child: Text(
                      'الباب ${ArabicTextUtils.formatNumber(part.number, useArabicIndic: useAr)}  ·  ${part.title}',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: AppTypography.uiFont,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: p.inkMuted,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  ch.title,
                  textAlign: TextAlign.center,
                  style: AppTypography.classicalHeading(
                    fontSize: (s.fontSize + 7).clamp(24, 38),
                    color: p.ink,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'الفصل ${ArabicTextUtils.formatNumber(ch.id, useArabicIndic: useAr)} من ${ArabicTextUtils.formatNumber(widget.allChapters.length, useArabicIndic: useAr)}',
                      style: TextStyle(
                        fontFamily: AppTypography.uiFont,
                        fontSize: 12,
                        color: p.inkSubtle,
                      ),
                    ),
                    Text(
                      '  ·  ',
                      style: TextStyle(color: p.brassAccent, fontSize: 12),
                    ),
                    Text(
                      ArabicTextUtils.formatReadingTime(
                        ch.wordCount,
                        useArabicIndic: useAr,
                      ),
                      style: TextStyle(
                        fontFamily: AppTypography.uiFont,
                        fontSize: 12,
                        color: p.inkSubtle,
                      ),
                    ),
                  ],
                ),
                const OrnamentalRule(padding: EdgeInsets.symmetric(vertical: 20)),

                // Search highlight banner when opened from SearchScreen
                if (widget.highlightQuery != null &&
                    widget.highlightQuery!.isNotEmpty) ...[
                  Container(
                    margin: const EdgeInsets.only(bottom: 18),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: p.searchMatchBg.withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: p.brassAccent.withValues(alpha: 0.45),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.search_rounded, size: 17, color: p.ink),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'تم تمييز نتائج البحث عن «${widget.highlightQuery}»',
                            style: TextStyle(
                              fontFamily: AppTypography.uiFont,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: p.ink,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                // Matn Section (always distinguished when verified!)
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
                          highlightEntry: highlights.cast<HighlightEntry?>().firstWhere(
                                (h) =>
                                    h?.chapterIndex == ch.index &&
                                    h?.paragraphIndex == i,
                                orElse: () => null,
                              ),
                        ),
                    ],
                  ),

                // Matn-only empty fallback when a section continues Sharḥ directly
                if (s.matnOnlyMode && matnParas.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: p.surface,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                      border: Border.all(color: p.hairline),
                    ),
                    child: Column(
                      children: [
                        Icon(Icons.auto_stories_outlined,
                            size: 28, color: p.brassAccent),
                        const SizedBox(height: 10),
                        Text(
                          'هذا الفصل يتابع الشرح دون متنٍ مستقل في أوله',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: AppTypography.uiFont,
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                            color: p.ink,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'يمكنك إيقاف وضع «المتن فقط» لقراءة شرح ابن هشام الكامل لهذا الفصل.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: AppTypography.uiFont,
                            fontSize: 13,
                            color: p.inkMuted,
                          ),
                        ),
                        const SizedBox(height: 14),
                        FilledButton.tonal(
                          onPressed: () => ref
                              .read(readerSettingsProvider.notifier)
                              .toggleMatnOnlyMode(),
                          child: const Text('عرض الشرح الكامل'),
                        ),
                      ],
                    ),
                  ),

                // Sharh Section
                if (!s.matnOnlyMode && sharhParas.isNotEmpty) ...[
                  if (matnParas.isNotEmpty && s.highlightMatn)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        children: [
                          Container(
                            width: 14,
                            height: 2,
                            color: p.dewInk.withValues(alpha: 0.65),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'الشَّرْح',
                            style: TextStyle(
                              fontFamily: AppTypography.uiFont,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: p.dewInk,
                            ),
                          ),
                        ],
                      ),
                    ),
                  for (int j = 0; j < sharhParas.length; j++)
                    _buildParagraph(
                      context: context,
                      paragraphIndex: matnParas.length + j,
                      rawText: sharhParas[j],
                      isMatn: false,
                      highlightEntry: highlights.cast<HighlightEntry?>().firstWhere(
                            (h) =>
                                h?.chapterIndex == ch.index &&
                                h?.paragraphIndex == matnParas.length + j,
                            orElse: () => null,
                          ),
                    ),
                ],

                // Footer navigation & related sections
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
      color: isMatn && s.highlightMatn
          ? (p.isDark ? p.ink : const Color(0xFF2B1C16))
          : p.ink,
      fontWeight: isMatn && s.highlightMatn ? FontWeight.w700 : FontWeight.w400,
    );

    final textAlign = isVerseLike
        ? TextAlign.center
        : (s.justifyText ? TextAlign.justify : TextAlign.right);

    final Widget textWidget;
    if (widget.highlightQuery != null && widget.highlightQuery!.isNotEmpty) {
      textWidget = Text.rich(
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
      );
    } else {
      textWidget = Text(display, style: baseStyle, textAlign: textAlign);
    }

    return Padding(
      padding: EdgeInsets.only(bottom: isMatn ? 10 : 18),
      child: GestureDetector(
        onLongPress: () => _openAnnotationSheet(
          paragraphIndex,
          rawText,
          highlightEntry,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Stack(
                children: [
                  Container(
                    width: double.infinity,
                    padding: highlightEntry != null || isVerseLike
                        ? const EdgeInsets.fromLTRB(12, 8, 16, 8)
                        : EdgeInsets.zero,
                    decoration: BoxDecoration(
                      color: highlightEntry != null
                          ? p.highlightColorFor(highlightEntry.colorToken)
                          : isVerseLike
                              ? p.surfaceSunken.withValues(alpha: 0.45)
                              : null,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: textWidget,
                  ),
                  if (isVerseLike && highlightEntry == null)
                    Positioned(
                      top: 0,
                      bottom: 0,
                      right: 0,
                      width: 3,
                      child: ColoredBox(
                        color: p.brassAccent.withValues(alpha: 0.6),
                      ),
                    ),
                ],
              ),
            ),
            if (highlightEntry?.note != null &&
                highlightEntry!.note!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () => _openAnnotationSheet(
                      paragraphIndex,
                      rawText,
                      highlightEntry,
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        color: p.surfaceElevated,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: p.hairline, width: 0.8),
                      ),
                      child: Stack(
                        children: [
                          Positioned(
                            top: 0,
                            bottom: 0,
                            right: 0,
                            width: 3,
                            child: ColoredBox(
                              color: p.highlightSwatchFor(
                                highlightEntry.colorToken,
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(12, 8, 15, 8),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  Icons.edit_note_rounded,
                                  size: 16,
                                  color: p.highlightSwatchFor(
                                    highlightEntry.colorToken,
                                  ),
                                ),
                                const SizedBox(width: 6),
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
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            // Subtle unobtrusive quick-annotate bar on non-matn/matn tail for discoverability
            if (paragraphIndex == 0 && highlightEntry == null)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => _openAnnotationSheet(
                    paragraphIndex,
                    rawText,
                    highlightEntry,
                  ),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  icon: Icon(
                    Icons.border_color_outlined,
                    size: 13,
                    color: p.inkSubtle.withValues(alpha: 0.72),
                  ),
                  label: Text(
                    'تظليل / حاشية',
                    style: TextStyle(
                      fontFamily: AppTypography.uiFont,
                      fontSize: 10.5,
                      color: p.inkSubtle.withValues(alpha: 0.8),
                    ),
                  ),
                ),
              ),
            if (highlightEntry == null && paragraphIndex > 0)
              // Allow copy/annotate cleanly via long-press (zero visual clutter)
              const SizedBox.shrink(),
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
          const SnackBar(content: Text('حُفظ التظليل في مكتبتك')),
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
