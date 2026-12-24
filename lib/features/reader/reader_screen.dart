import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design/app_colors.dart';
import '../../core/design/app_spacing.dart';
import '../../core/design/app_typography.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/utils/arabic_text_utils.dart';
import '../../core/utils/book_content_parser.dart';
import '../../core/utils/screen_awake_service.dart';
import '../../core/widgets/agy_primitives.dart';
import '../../data/book_catalog.dart';
import '../../data/models/book_models.dart';
import '../../state/providers.dart';
import 'widgets/editorial_info_sheet.dart';
import 'widgets/highlight_note_dialog.dart';
import 'widgets/in_chapter_find_bar.dart';
import 'widgets/matn_card.dart';
import 'widgets/reader_settings_sheet.dart';
import 'widgets/related_sections_card.dart';

/// World-class, distraction-free Reader built with Google Antigravity Mobile aesthetics.
/// Features:
/// - Smart zero-wording-loss Arabic discourse segmentation (breaks 900–4,400 char walls)
/// - Anti-halation reading ink, optical font scaling, and dimmer veil
/// - Auto-hiding chrome on scroll + true fullscreen Zen/Focus mode
/// - In-chapter Find bar with match counter and smooth auto-scroll to every match
/// - Reading Focus Ruler, edge-tap RTL page flipping, scroll-anchor retention
/// - Native Android keep-screen-awake (zero extra plugins)
/// - Clean bilingual Arabic/English chrome while keeping book text & flipping RTL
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
  final TextEditingController _findController = TextEditingController();

  late int _currentIndex;
  bool _chromeVisible = true;
  bool _zenMode = false;
  bool _zenHintVisible = false;
  bool _findOpen = false;
  double _chapterFraction = 0.0;
  String? _activeHighlightQuery;
  int _activeMatchIndex = 0;
  int _totalMatchCount = 0;
  int _matchJumpToken = 0;
  bool _lastKeepAwake = false;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialChapterIndex;
    _activeHighlightQuery = widget.highlightQuery;
    if (widget.highlightQuery != null && widget.highlightQuery!.isNotEmpty) {
      _findController.text = widget.highlightQuery!;
    }
    _pageController = PageController(initialPage: widget.initialChapterIndex);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final settings = ref.read(readerSettingsProvider);
      _syncWakeLock(settings.keepScreenAwake);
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

  void _syncWakeLock(bool enabled) {
    if (_lastKeepAwake == enabled) return;
    _lastKeepAwake = enabled;
    ScreenAwakeService.setEnabled(enabled);
  }

  void _setZenMode(bool enabled) {
    setState(() {
      _zenMode = enabled;
      _zenHintVisible = enabled;
      _chromeVisible = !enabled;
      if (enabled) _findOpen = false;
    });
    if (enabled) {
      FocusManager.instance.primaryFocus?.unfocus();
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    } else {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    }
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
    if (_lastKeepAwake) {
      ScreenAwakeService.setEnabled(false);
    }
    if (_zenMode) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    }
    _findController.dispose();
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
      _activeMatchIndex = 0;
      _totalMatchCount = 0;
      if (highlightQuery != null && highlightQuery.isNotEmpty) {
        _findController.text = highlightQuery;
        _matchJumpToken++;
      } else {
        _findController.clear();
        _findOpen = false;
      }
      if (!_zenMode) _chromeVisible = true;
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
      _activeMatchIndex = 0;
      _totalMatchCount = 0;
      _findOpen = false;
      _findController.clear();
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

  void _handleScrollChrome(double deltaY, double offset, double maxExtent) {
    if (_findOpen || _zenMode) return;
    if (offset < 48 || (maxExtent > 0 && offset > maxExtent - 48)) {
      if (!_chromeVisible) setState(() => _chromeVisible = true);
      return;
    }
    if (deltaY > 14 && _chromeVisible) {
      setState(() => _chromeVisible = false);
    } else if (deltaY < -10 && !_chromeVisible) {
      setState(() => _chromeVisible = true);
    }
  }

  void _handleBodyTapUp(
    TapUpDetails details,
    double width,
    int chapterCount,
    bool tapEdgesToTurn,
  ) {
    if (_findOpen) return;
    if (_zenMode) {
      setState(() => _zenHintVisible = !_zenHintVisible);
      return;
    }
    if (tapEdgesToTurn && width >= 300) {
      final dx = details.localPosition.dx;
      final edge = width * 0.16;
      // Book is strictly RTL: left edge = next chapter, right edge = previous chapter.
      if (dx <= edge) {
        if (_currentIndex < chapterCount - 1) {
          _jumpToChapter(_currentIndex + 1);
          return;
        }
      } else if (dx >= width - edge) {
        if (_currentIndex > 0) {
          _jumpToChapter(_currentIndex - 1);
          return;
        }
      }
    }
    setState(() => _chromeVisible = !_chromeVisible);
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

    // Keep native wake lock synchronized with setting changes.
    if (_lastKeepAwake != settings.keepScreenAwake) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _syncWakeLock(settings.keepScreenAwake);
      });
    }

    final dimmerAlpha = (1.0 - settings.readingBrightness).clamp(0.0, 0.45);

    return Scaffold(
      backgroundColor: p.canvas,
      body: chaptersAsync.when(
        loading: () => const AgyLoadingState(),
        error: (_, __) => AgyEmptyState(
          icon: Icons.error_outline_rounded,
          title: t.openChapterErrorTitle,
          message: t.loadBookErrorBody,
          actionLabel: widget.embedded ? null : t.back,
          onAction: widget.embedded ? null : () => Navigator.of(context).pop(),
        ),
        data: (chapters) {
          final safeIdx = _currentIndex.clamp(0, chapters.length - 1);
          final chapter = chapters[safeIdx];
          final isBookmarked =
              bookmarks.any((b) => b.chapterIndex == chapter.index);
          final isCompleted =
              progress.completedChapters.contains(chapter.index);

          return LayoutBuilder(
            builder: (context, constraints) {
              return Stack(
                children: [
                  // Horizontal RTL PageView with scroll auto-hide & edge-tap page flipping
                  GestureDetector(
                    behavior: HitTestBehavior.translucent,
                    onTapUp: (details) => _handleBodyTapUp(
                      details,
                      constraints.maxWidth,
                      chapters.length,
                      settings.tapEdgesToTurn,
                    ),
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
                          topChromePadding: _zenMode ? 24 : 68,
                          bottomChromePadding: _zenMode ? 40 : 96,
                          highlightQuery:
                              idx == safeIdx ? _activeHighlightQuery : null,
                          activeMatchIndex:
                              idx == safeIdx ? _activeMatchIndex : 0,
                          matchJumpToken: idx == safeIdx ? _matchJumpToken : 0,
                          onMatchesUpdated: (total) {
                            if (idx == safeIdx &&
                                mounted &&
                                _totalMatchCount != total) {
                              WidgetsBinding.instance.addPostFrameCallback((_) {
                                if (!mounted || idx != _currentIndex) return;
                                setState(() {
                                  _totalMatchCount = total;
                                  if (_activeMatchIndex >= total) {
                                    _activeMatchIndex = 0;
                                  }
                                });
                              });
                            }
                          },
                          onClearHighlight: () => setState(() {
                            _activeHighlightQuery = null;
                            _findController.clear();
                            _findOpen = false;
                            _totalMatchCount = 0;
                            _activeMatchIndex = 0;
                          }),
                          onScrollDelta: (delta, offset, max) {
                            if (idx == _currentIndex) {
                              _handleScrollChrome(delta, offset, max);
                            }
                          },
                          onProgressChanged: (offset, fraction) {
                            if (idx == _currentIndex &&
                                mounted &&
                                (_chapterFraction - fraction).abs() > 0.008) {
                              setState(() => _chapterFraction = fraction);
                            }
                          },
                          onNavigateChapter: _jumpToChapter,
                        ),
                      ),
                    ),
                  ),

                  // Soft top edge fade in Focus/Zen mode so scrolled glyphs don't clip harshly
                  if (_zenMode)
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      height: MediaQuery.viewPaddingOf(context).top + 28,
                      child: IgnorePointer(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                p.canvas,
                                p.canvas.withValues(alpha: 0.0),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),

                  // Whisper-thin top progress line (stays visible even in Focus/Zen mode)
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: SafeArea(
                      bottom: false,
                      child: LinearProgressIndicator(
                        value: _chapterFraction.clamp(0.0, 1.0),
                        minHeight: _zenMode ? 1.5 : 2,
                        backgroundColor: Colors.transparent,
                        color: _zenMode
                            ? p.accent.withValues(alpha: 0.6)
                            : p.accent,
                      ),
                    ),
                  ),

                  // Minimal Top Header OR In-Chapter Find Bar
                  if (!_zenMode)
                    AnimatedPositioned(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOutCubic,
                      top: (_chromeVisible || _findOpen) ? 0 : -104,
                      left: 0,
                      right: 0,
                      child: AnimatedOpacity(
                        duration: const Duration(milliseconds: 160),
                        opacity: (_chromeVisible || _findOpen) ? 1 : 0,
                        child: _findOpen
                            ? InChapterFindBar(
                                controller: _findController,
                                strings: t,
                                useArabicNumerals: useAr,
                                query: _activeHighlightQuery ?? '',
                                currentMatchIndex: _activeMatchIndex,
                                totalMatches: _totalMatchCount,
                                onChanged: (val) => setState(() {
                                  final trimmed = val.trim();
                                  _activeHighlightQuery =
                                      trimmed.isEmpty ? null : trimmed;
                                  _activeMatchIndex = 0;
                                  if (trimmed.isNotEmpty) _matchJumpToken++;
                                }),
                                onPrevious: () {
                                  if (_totalMatchCount == 0) return;
                                  setState(() {
                                    _activeMatchIndex = (_activeMatchIndex -
                                            1 +
                                            _totalMatchCount) %
                                        _totalMatchCount;
                                    _matchJumpToken++;
                                  });
                                },
                                onNext: () {
                                  if (_totalMatchCount == 0) return;
                                  setState(() {
                                    _activeMatchIndex =
                                        (_activeMatchIndex + 1) %
                                            _totalMatchCount;
                                    _matchJumpToken++;
                                  });
                                },
                                onClose: () {
                                  FocusManager.instance.primaryFocus?.unfocus();
                                  setState(() {
                                    _findOpen = false;
                                  });
                                },
                              )
                            : _buildHeader(
                                context: context,
                                p: p,
                                t: t,
                                chapter: chapter,
                                settings: settings,
                                isBookmarked: isBookmarked,
                                isCompleted: isCompleted,
                              ),
                      ),
                    ),

                  // Signature Floating Bottom Pill
                  if (!_zenMode)
                    AnimatedPositioned(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOutCubic,
                      bottom: _chromeVisible ? 0 : -112,
                      left: 0,
                      right: 0,
                      child: AnimatedOpacity(
                        duration: const Duration(milliseconds: 160),
                        opacity: _chromeVisible ? 1 : 0,
                        child: _buildBottomPill(
                          context: context,
                          p: p,
                          t: t,
                          chapter: chapter,
                          chapterCount: chapters.length,
                          safeIdx: safeIdx,
                          isCompleted: isCompleted,
                          useAr: useAr,
                        ),
                      ),
                    ),

                  // Subtle exit pill visible only when tapped in Focus/Zen mode
                  if (_zenMode)
                    AnimatedPositioned(
                      duration: const Duration(milliseconds: 200),
                      curve: Curves.easeOutCubic,
                      bottom: _zenHintVisible ? 20 : -64,
                      left: 0,
                      right: 0,
                      child: Center(
                        child: Material(
                          color: p.surfaceElevated.withValues(alpha: 0.94),
                          shape: StadiumBorder(
                            side: BorderSide(color: p.border),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            onTap: () => _setZenMode(false),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 9,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.fullscreen_exit_rounded,
                                    size: 16,
                                    color: p.ink,
                                  ),
                                  const SizedBox(width: 7),
                                  Text(
                                    t.exitZenMode,
                                    style: TextStyle(
                                      fontFamily: AppTypography.uiFont,
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w500,
                                      color: p.ink,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                  // Non-interactive soft brightness dimmer for late-night comfort
                  if (dimmerAlpha > 0.005)
                    Positioned.fill(
                      child: IgnorePointer(
                        child: ColoredBox(
                          color: Colors.black.withValues(alpha: dimmerAlpha),
                        ),
                      ),
                    ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildHeader({
    required BuildContext context,
    required AgyPalette p,
    required AppStrings t,
    required BookChapter chapter,
    required ReaderSettings settings,
    required bool isBookmarked,
    required bool isCompleted,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: p.canvas,
        border: Border(
          bottom: BorderSide(color: p.divider, width: 0.75),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Row(
            children: [
              if (!widget.embedded) ...[
                AgyCircleButton(
                  icon: Icons.arrow_back_rounded,
                  tooltip: t.back,
                  size: 36,
                  onPressed: () {
                    ScaffoldMessenger.of(context).hideCurrentSnackBar();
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
                  textAlign: Directionality.of(context) == TextDirection.ltr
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
                    value: 'find',
                    child: _menuRow(p, Icons.search_rounded, t.findInChapter),
                  ),
                  PopupMenuItem(
                    value: 'zen',
                    child: _menuRow(
                      p,
                      Icons.fullscreen_rounded,
                      t.enterZenMode,
                    ),
                  ),
                  PopupMenuItem(
                    value: 'bookmark',
                    child: _menuRow(
                      p,
                      isBookmarked
                          ? Icons.bookmark_rounded
                          : Icons.bookmark_outline_rounded,
                      isBookmarked ? t.removeBookmark : t.addBookmark,
                      color: isBookmarked ? p.dotOrange : p.ink,
                    ),
                  ),
                  PopupMenuItem(
                    value: 'completed',
                    child: _menuRow(
                      p,
                      isCompleted
                          ? Icons.check_circle_rounded
                          : Icons.check_circle_outline_rounded,
                      isCompleted ? t.unmarkCompleted : t.markCompleted,
                      color: isCompleted ? p.dotGreen : p.ink,
                    ),
                  ),
                  const PopupMenuDivider(),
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
                      settings.showTashkeel ? t.hideTashkeel : t.showTashkeel,
                    ),
                  ),
                  PopupMenuItem(
                    value: 'copy_chapter',
                    child: _menuRow(
                      p,
                      Icons.copy_all_rounded,
                      t.copyChapterText,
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
    );
  }

  Widget _buildBottomPill({
    required BuildContext context,
    required AgyPalette p,
    required AppStrings t,
    required BookChapter chapter,
    required int chapterCount,
    required int safeIdx,
    required bool isCompleted,
    required bool useAr,
  }) {
    return Padding(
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
                  color: Colors.black.withValues(alpha: p.isDark ? 0.45 : 0.08),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                IconButton(
                  tooltip: t.previousChapter,
                  onPressed:
                      safeIdx > 0 ? () => _jumpToChapter(safeIdx - 1) : null,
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
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          AgyStatusDot(
                            color: isCompleted ? p.dotGreen : p.accent,
                            size: 6,
                          ),
                          const SizedBox(width: 7),
                          Text(
                            '${ArabicTextUtils.formatNumber(chapter.id, useArabicIndic: useAr)} / ${ArabicTextUtils.formatNumber(chapterCount, useArabicIndic: useAr)}',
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
                  onPressed: () => showReaderSettingsSheet(context),
                  icon: Icon(
                    Icons.text_fields_rounded,
                    size: 18,
                    color: p.ink,
                  ),
                ),
                IconButton(
                  tooltip: t.nextChapter,
                  onPressed: safeIdx < chapterCount - 1
                      ? () => _jumpToChapter(safeIdx + 1)
                      : null,
                  icon: Icon(
                    Icons.arrow_forward_rounded,
                    size: 18,
                    color: safeIdx < chapterCount - 1 ? p.ink : p.inkSubtle,
                  ),
                ),
              ],
            ),
          ),
        ),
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
      case 'find':
        setState(() {
          _findOpen = true;
          _chromeVisible = true;
          if (_activeHighlightQuery != null &&
              _findController.text != _activeHighlightQuery) {
            _findController.text = _activeHighlightQuery!;
          }
        });
        break;
      case 'zen':
        _setZenMode(true);
        break;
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
            content: Text(isBookmarked ? t.bookmarkRemoved : t.bookmarkAdded),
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
      case 'copy_chapter':
        final settings = ref.read(readerSettingsProvider);
        final body = settings.showTashkeel
            ? chapter.fullText
            : ArabicTextUtils.stripTashkeel(chapter.fullText);
        final formatted = ArabicTextUtils.formatCitation(
          quote: body,
          chapterTitle: chapter.title,
        );
        Clipboard.setData(ClipboardData(text: formatted));
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(t.copiedChapterText)),
        );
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
  final double topChromePadding;
  final double bottomChromePadding;
  final String? highlightQuery;
  final int activeMatchIndex;
  final int matchJumpToken;
  final ValueChanged<int> onMatchesUpdated;
  final VoidCallback onClearHighlight;
  final void Function(double deltaY, double offset, double maxExtent)
      onScrollDelta;
  final void Function(double offset, double fraction) onProgressChanged;
  final ValueChanged<int> onNavigateChapter;

  const _ChapterPage({
    required this.chapter,
    required this.allChapters,
    required this.settings,
    required this.strings,
    required this.topChromePadding,
    required this.bottomChromePadding,
    this.highlightQuery,
    required this.activeMatchIndex,
    required this.matchJumpToken,
    required this.onMatchesUpdated,
    required this.onClearHighlight,
    required this.onScrollDelta,
    required this.onProgressChanged,
    required this.onNavigateChapter,
  });

  @override
  ConsumerState<_ChapterPage> createState() => _ChapterPageState();
}

class _ChapterPageState extends ConsumerState<_ChapterPage> {
  final ScrollController _scrollController = ScrollController();
  final Map<String, GlobalKey> _segmentKeys = {};
  final List<String> _matchKeysOrdered = [];

  Timer? _persistDebounce;
  bool _restored = false;
  String? _focusedBlockKey;
  int _lastJumpToken = -1;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_handleScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.highlightQuery != null &&
          widget.highlightQuery!.trim().isNotEmpty) {
        _scrollToActiveMatch();
      } else {
        _restoreOffset();
      }
    });
  }

  @override
  void didUpdateWidget(covariant _ChapterPage oldWidget) {
    super.didUpdateWidget(oldWidget);

    final layoutChanged = oldWidget.settings.fontSize !=
            widget.settings.fontSize ||
        oldWidget.settings.lineHeight != widget.settings.lineHeight ||
        oldWidget.settings.fontFamily != widget.settings.fontFamily ||
        oldWidget.settings.horizontalMargin !=
            widget.settings.horizontalMargin ||
        oldWidget.settings.smartParagraphs != widget.settings.smartParagraphs ||
        oldWidget.settings.matnOnlyMode != widget.settings.matnOnlyMode;

    if (layoutChanged && _scrollController.hasClients) {
      final oldMax = _scrollController.position.maxScrollExtent;
      final savedFraction = oldMax > 0
          ? (_scrollController.offset / oldMax).clamp(0.0, 1.0)
          : 0.0;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !_scrollController.hasClients) return;
        final newMax = _scrollController.position.maxScrollExtent;
        if (newMax > 0) {
          _scrollController.jumpTo((savedFraction * newMax).clamp(0.0, newMax));
        }
      });
    }

    if (oldWidget.matchJumpToken != widget.matchJumpToken ||
        (oldWidget.highlightQuery != widget.highlightQuery &&
            widget.highlightQuery != null &&
            widget.highlightQuery!.trim().isNotEmpty)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _scrollToActiveMatch();
      });
    }
  }

  void _scrollToActiveMatch() {
    if (!mounted || _matchKeysOrdered.isEmpty) return;
    if (_lastJumpToken == widget.matchJumpToken && widget.matchJumpToken != 0) {
      return;
    }
    _lastJumpToken = widget.matchJumpToken;
    final idx = widget.activeMatchIndex.clamp(0, _matchKeysOrdered.length - 1);
    final keyId = _matchKeysOrdered[idx];
    final key = _segmentKeys[keyId];
    final targetContext = key?.currentContext;
    if (targetContext != null) {
      Scrollable.ensureVisible(
        targetContext,
        alignment: 0.25,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
      if (widget.settings.focusRulerMode) {
        setState(() => _focusedBlockKey = keyId);
      }
    }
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

  GlobalKey _keyFor(String id) => _segmentKeys.putIfAbsent(id, GlobalKey.new);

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

    final normQuery = widget.highlightQuery == null
        ? ''
        : ArabicTextUtils.normalizeForSearch(widget.highlightQuery!).trim();
    _matchKeysOrdered.clear();

    // Pre-scan matn & sharh display segments to track ordered matches accurately.
    final renderedMatn = <({
      int paragraphIndex,
      String rawText,
      String keyId,
      bool matches,
    })>[];
    for (int i = 0; i < matnParas.length; i++) {
      final raw = matnParas[i];
      final keyId = 'm_$i';
      final matches = normQuery.isNotEmpty &&
          ArabicTextUtils.normalizeForSearch(raw).contains(normQuery);
      if (matches) _matchKeysOrdered.add(keyId);
      renderedMatn.add((
        paragraphIndex: i,
        rawText: raw,
        keyId: keyId,
        matches: matches,
      ));
    }

    final renderedSharh = <({
      int paragraphIndex,
      String rawParagraph,
      List<TextSegment> segments,
    })>[];
    if (!s.matnOnlyMode) {
      for (int j = 0; j < sharhParas.length; j++) {
        final pIdx = matnParas.length + j;
        final raw = sharhParas[j];
        final segs = s.smartParagraphs
            ? BookContentParser.segmentSharhParagraph(raw)
            : [TextSegment(kind: TextSegmentKind.prose, text: raw)];
        for (int k = 0; k < segs.length; k++) {
          final keyId = 's_${pIdx}_$k';
          if (normQuery.isNotEmpty &&
              ArabicTextUtils.normalizeForSearch(segs[k].text)
                  .contains(normQuery)) {
            _matchKeysOrdered.add(keyId);
          }
        }
        renderedSharh.add((
          paragraphIndex: pIdx,
          rawParagraph: raw,
          segments: segs,
        ));
      }
    }

    widget.onMatchesUpdated(_matchKeysOrdered.length);

    final activeKeyId = _matchKeysOrdered.isNotEmpty
        ? _matchKeysOrdered[
            widget.activeMatchIndex.clamp(0, _matchKeysOrdered.length - 1)]
        : null;

    return SelectionArea(
      child: Listener(
        onPointerSignal: (event) {
          if (event is PointerScrollEvent && _scrollController.hasClients) {
            widget.onScrollDelta(
              event.scrollDelta.dy,
              _scrollController.offset,
              _scrollController.position.maxScrollExtent,
            );
          }
        },
        child: NotificationListener<ScrollUpdateNotification>(
          onNotification: (notification) {
            if (notification.dragDetails != null &&
                notification.scrollDelta != null) {
              widget.onScrollDelta(
                notification.scrollDelta!,
                notification.metrics.pixels,
                notification.metrics.maxScrollExtent,
              );
            }
            return false;
          },
          child: Scrollbar(
            controller: _scrollController,
            child: SingleChildScrollView(
              controller: _scrollController,
              padding: EdgeInsets.fromLTRB(
                s.horizontalMargin,
                MediaQuery.viewPaddingOf(context).top + widget.topChromePadding,
                s.horizontalMargin,
                bottomInset + widget.bottomChromePadding,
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
                          color: p.readingInkMatn,
                          height: 1.35,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Divider(color: p.divider, height: 1),
                      const SizedBox(height: 22),

                      if (widget.highlightQuery != null &&
                          widget.highlightQuery!.isNotEmpty)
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

                      if (renderedMatn.isNotEmpty)
                        MatnCard(
                          highlighted: s.highlightMatn,
                          label: t.matnLabel,
                          children: [
                            for (final item in renderedMatn)
                              _buildBlock(
                                keyId: item.keyId,
                                paragraphIndex: item.paragraphIndex,
                                rawParagraph: item.rawText,
                                displaySource: item.rawText,
                                kind: TextSegmentKind.prose,
                                isMatn: true,
                                isActiveMatch: item.keyId == activeKeyId,
                                strings: t,
                                showAnnotationBelow: true,
                                highlightEntry: _findHighlight(
                                  highlights,
                                  ch.index,
                                  item.paragraphIndex,
                                ),
                              ),
                          ],
                        ),

                      if (s.matnOnlyMode && matnParas.isEmpty)
                        SelectionContainer.disabled(
                          child: Directionality(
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
                        ),

                      if (renderedSharh.isNotEmpty) ...[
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
                        for (final para in renderedSharh)
                          for (int k = 0; k < para.segments.length; k++)
                            _buildBlock(
                              keyId: 's_${para.paragraphIndex}_$k',
                              paragraphIndex: para.paragraphIndex,
                              rawParagraph: para.rawParagraph,
                              displaySource: para.segments[k].text,
                              kind: para.segments[k].kind,
                              isMatn: false,
                              isActiveMatch:
                                  's_${para.paragraphIndex}_$k' == activeKeyId,
                              strings: t,
                              showAnnotationBelow:
                                  k == para.segments.length - 1,
                              highlightEntry: _findHighlight(
                                highlights,
                                ch.index,
                                para.paragraphIndex,
                              ),
                            ),
                      ],

                      // Quiet end-of-chapter ornament-free rule
                      Padding(
                        padding: const EdgeInsets.only(top: 12, bottom: 4),
                        child: Center(
                          child: Directionality(
                            textDirection: t.lang.textDirection,
                            child: Text(
                              '·  ${t.endOfChapterLabel}  ·',
                              style: TextStyle(
                                fontFamily: AppTypography.uiFont,
                                fontSize: 11.5,
                                color: p.inkSubtle,
                              ),
                            ),
                          ),
                        ),
                      ),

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
        ),
      ),
    );
  }

  HighlightEntry? _findHighlight(
    List<HighlightEntry> highlights,
    int chapterIndex,
    int paragraphIndex,
  ) {
    for (final h in highlights) {
      if (h.chapterIndex == chapterIndex &&
          h.paragraphIndex == paragraphIndex) {
        return h;
      }
    }
    return null;
  }

  Widget _buildBlock({
    required String keyId,
    required int paragraphIndex,
    required String rawParagraph,
    required String displaySource,
    required TextSegmentKind kind,
    required bool isMatn,
    required bool isActiveMatch,
    required AppStrings strings,
    required bool showAnnotationBelow,
    required HighlightEntry? highlightEntry,
  }) {
    final p = context.palette;
    final s = widget.settings;
    final display = _displayText(displaySource);

    final hasRule = !isMatn &&
        (kind == TextSegmentKind.question ||
            kind == TextSegmentKind.answer ||
            kind == TextSegmentKind.citation ||
            kind == TextSegmentKind.verse);
    final isNote = !isMatn && kind == TextSegmentKind.note;
    final isHeading = !isMatn && kind == TextSegmentKind.heading;
    final isVerseLike = !isMatn && kind == TextSegmentKind.verse;

    final baseStyle = AppTypography.readingBody(
      fontFamily: s.fontFamily,
      fontSize: isMatn ? s.fontSize + 0.5 : s.fontSize,
      lineHeight: s.lineHeight,
      color: (isMatn && s.highlightMatn) ? p.readingInkMatn : p.readingInk,
      fontWeight: isMatn && s.highlightMatn ? FontWeight.w700 : FontWeight.w400,
    );

    final textAlign = s.justifyText ? TextAlign.justify : TextAlign.right;

    final Widget textWidget =
        (widget.highlightQuery != null && widget.highlightQuery!.isNotEmpty)
            ? Text.rich(
                TextSpan(
                  children: ArabicTextUtils.buildHighlightedSpans(
                    text: display,
                    query: widget.highlightQuery!,
                    baseStyle: baseStyle,
                    highlightStyle: baseStyle.copyWith(
                      backgroundColor: isActiveMatch
                          ? p.dotOrange.withValues(alpha: 0.42)
                          : p.searchMatchBg,
                      color: p.searchMatchInk,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                textAlign: textAlign,
              )
            : Text(display, style: baseStyle, textAlign: textAlign);

    String? cueLabel;
    Color? ruleColor;
    if (!isMatn) {
      switch (kind) {
        case TextSegmentKind.question:
          cueLabel = strings.questionCueLabel;
          ruleColor = p.readingRuleQuestion;
          break;
        case TextSegmentKind.answer:
          cueLabel = strings.answerCueLabel;
          ruleColor = p.readingRuleAnswer;
          break;
        case TextSegmentKind.note:
          cueLabel = strings.noteCueLabel;
          break;
        case TextSegmentKind.citation:
        case TextSegmentKind.verse:
          ruleColor = p.matnRule;
          break;
        case TextSegmentKind.prose:
        case TextSegmentKind.heading:
          break;
      }
    }

    final isRulerActive = s.focusRulerMode && _focusedBlockKey != null;
    final opacity =
        isRulerActive ? (_focusedBlockKey == keyId ? 1.0 : 0.36) : 1.0;

    final bottomGap = isMatn ? 8.0 : (s.fontSize * 0.72).clamp(12.0, 22.0);
    final topGap = isHeading ? 10.0 : (isVerseLike ? 4.0 : 0.0);

    Widget content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (cueLabel != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Directionality(
              textDirection: strings.lang.textDirection,
              child: Text(
                cueLabel,
                style: TextStyle(
                  fontFamily: AppTypography.uiFont,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: ruleColor ?? p.inkSubtle,
                ),
              ),
            ),
          ),
        textWidget,
      ],
    );

    if (highlightEntry != null) {
      content = Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: p.highlightColorFor(highlightEntry.colorToken),
          borderRadius: BorderRadius.circular(10),
        ),
        child: content,
      );
    } else if (isNote) {
      content = Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: p.border, width: 0.75),
        ),
        child: content,
      );
    } else if (hasRule && ruleColor != null) {
      content = ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: Stack(
          children: [
            Positioned(
              top: 3,
              bottom: 3,
              right: 0,
              width: 2,
              child: ColoredBox(color: ruleColor),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 2, 14, 2),
              child: content,
            ),
          ],
        ),
      );
    }

    return Padding(
      key: _keyFor(keyId),
      padding: EdgeInsets.only(top: topGap, bottom: bottomGap),
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 180),
        opacity: opacity,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: s.focusRulerMode
              ? () => setState(() => _focusedBlockKey = keyId)
              : null,
          onLongPress: () => _openAnnotationSheet(
            paragraphIndex,
            rawParagraph,
            highlightEntry,
            strings,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              content,
              if (showAnnotationBelow &&
                  highlightEntry?.note != null &&
                  highlightEntry!.note!.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Directionality(
                    textDirection: strings.lang.textDirection,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () => _openAnnotationSheet(
                        paragraphIndex,
                        rawParagraph,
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
