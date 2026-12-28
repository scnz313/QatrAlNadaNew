import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design/app_colors.dart';
import '../../core/design/app_spacing.dart';
import '../../core/design/app_typography.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/utils/arabic_text_utils.dart';
import '../../core/utils/book_content_parser.dart';
import '../../core/utils/highlight_span_builder.dart';
import '../../core/utils/screen_awake_service.dart';
import '../../core/widgets/agy_primitives.dart';
import '../../data/book_catalog.dart';
import '../../data/models/book_models.dart';
import '../../data/study_resources_repository.dart';
import '../../state/providers.dart';
import 'widgets/editorial_info_sheet.dart';
import 'widgets/english_study_widgets.dart';
import 'widgets/highlight_note_dialog.dart';
import 'widgets/in_chapter_find_bar.dart';
import 'widgets/matn_card.dart';
import 'widgets/reader_settings_sheet.dart';
import 'widgets/related_sections_card.dart';
import 'widgets/word_lookup_sheet.dart';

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
  final String? targetHighlightId;
  final int? targetParagraphIndex;
  final bool openInMatnOnlyMode;
  final int requestToken;
  final bool embedded;
  final ValueChanged<int>? onChapterChanged;

  const ReaderScreen({
    super.key,
    required this.initialChapterIndex,
    this.highlightQuery,
    this.targetHighlightId,
    this.targetParagraphIndex,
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
  String? _pendingTargetHighlightId;
  int? _pendingTargetParagraphIndex;
  int _highlightJumpToken = 0;
  int _activeMatchIndex = 0;
  int _totalMatchCount = 0;
  int _matchJumpToken = 0;
  bool _lastKeepAwake = false;
  EnglishReadingMode _lastEnglishMode = EnglishReadingMode.parallel;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialChapterIndex;
    _activeHighlightQuery = widget.highlightQuery;
    _pendingTargetHighlightId = widget.targetHighlightId;
    _pendingTargetParagraphIndex = widget.targetParagraphIndex;
    if (widget.highlightQuery != null && widget.highlightQuery!.isNotEmpty) {
      _findController.text = widget.highlightQuery!;
    }
    if (widget.targetHighlightId != null) {
      _highlightJumpToken = 1;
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
      _pendingTargetHighlightId = null;
      _pendingTargetParagraphIndex = null;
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
    if (settings.englishReadingMode != EnglishReadingMode.arabicOnly) {
      _lastEnglishMode = settings.englishReadingMode;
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
                          targetHighlightId:
                              idx == safeIdx ? _pendingTargetHighlightId : null,
                          targetParagraphIndex: idx == safeIdx
                              ? _pendingTargetParagraphIndex
                              : null,
                          highlightJumpToken:
                              idx == safeIdx ? _highlightJumpToken : 0,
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

                  // Whisper-thin monochrome top progress hairline (stays visible in Focus/Zen mode)
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: SafeArea(
                      bottom: false,
                      child: LinearProgressIndicator(
                        value: _chapterFraction.clamp(0.0, 1.0),
                        minHeight: 1.5,
                        backgroundColor: Colors.transparent,
                        color: p.inkMuted.withValues(
                          alpha: _zenMode ? 0.30 : 0.45,
                        ),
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
    final isEnActive =
        settings.englishReadingMode != EnglishReadingMode.arabicOnly;
    return Container(
      decoration: BoxDecoration(
        color: p.canvas,
        border: Border(
          bottom: BorderSide(color: p.divider, width: 0.6),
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
                const SizedBox(width: 10),
              ],
              Expanded(
                child: Text(
                  t.chapterTitle(chapter),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textDirection: t.lang.textDirection,
                  textAlign: Directionality.of(context) == TextDirection.ltr
                      ? TextAlign.left
                      : TextAlign.right,
                  style: TextStyle(
                    fontFamily: AppTypography.uiFont,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: p.ink,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Semantics(
                button: true,
                toggled: isEnActive,
                label: t.toggleTranslationTooltip,
                child: Tooltip(
                  message: t.toggleTranslationTooltip,
                  child: Material(
                    color: isEnActive ? p.ink : p.surfaceElevated,
                    shape: StadiumBorder(
                      side: BorderSide(
                        color: isEnActive ? p.ink : p.border,
                        width: 0.9,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () {
                        final notifier =
                            ref.read(readerSettingsProvider.notifier);
                        if (isEnActive) {
                          notifier.setEnglishReadingMode(
                            EnglishReadingMode.arabicOnly,
                          );
                        } else {
                          notifier.setEnglishReadingMode(_lastEnglishMode);
                        }
                      },
                      child: SizedBox(
                        height: 36,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 11),
                          child: Center(
                            child: Text(
                              'EN',
                              style: TextStyle(
                                fontFamily: AppTypography.uiFont,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.3,
                                color: isEnActive ? p.canvas : p.inkMuted,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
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
                    value: 'translation',
                    child: _menuRow(
                      p,
                      Icons.translate_rounded,
                      isEnActive ? t.hideEnglishShort : t.englishParallel,
                      color: isEnActive ? p.ink : p.inkMuted,
                    ),
                  ),
                  PopupMenuItem(
                    value: 'add_note',
                    child: _menuRow(
                      p,
                      Icons.note_add_outlined,
                      t.addChapterNoteTitle,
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
                      color: isCompleted ? p.ink : p.inkMuted,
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
          constraints: const BoxConstraints(maxWidth: 400),
          child: Container(
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            decoration: BoxDecoration(
              color: p.surfaceElevated,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: p.border, width: 0.75),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: p.isDark ? 0.40 : 0.06),
                  blurRadius: 14,
                  offset: const Offset(0, 3),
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
                    size: 17,
                    color: safeIdx > 0 ? p.inkMuted : p.inkSubtle,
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
                            color: isCompleted ? p.ink : p.inkSubtle,
                            size: 5,
                          ),
                          const SizedBox(width: 7),
                          Text(
                            '${ArabicTextUtils.formatNumber(chapter.id, useArabicIndic: useAr)} / ${ArabicTextUtils.formatNumber(chapterCount, useArabicIndic: useAr)}',
                            style: TextStyle(
                              fontFamily: AppTypography.uiFont,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w500,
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
                              fontSize: 11.5,
                              color: p.inkSubtle,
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
                    size: 17,
                    color: p.inkMuted,
                  ),
                ),
                IconButton(
                  tooltip: t.nextChapter,
                  onPressed: safeIdx < chapterCount - 1
                      ? () => _jumpToChapter(safeIdx + 1)
                      : null,
                  icon: Icon(
                    Icons.arrow_forward_rounded,
                    size: 17,
                    color:
                        safeIdx < chapterCount - 1 ? p.inkMuted : p.inkSubtle,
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
      case 'translation':
        final current = ref.read(readerSettingsProvider).englishReadingMode;
        ref.read(readerSettingsProvider.notifier).setEnglishReadingMode(
              current == EnglishReadingMode.arabicOnly
                  ? _lastEnglishMode
                  : EnglishReadingMode.arabicOnly,
            );
        break;
      case 'add_note':
        showAnnotationSheet(
          context: context,
          chapter: chapter,
          isStandalone: true,
          onSave: ({
            required String colorToken,
            String? title,
            String? note,
            required List<String> tags,
          }) {
            ref.read(highlightsProvider.notifier).saveHighlight(
                  chapterIndex: chapter.index,
                  paragraphIndex: -1,
                  text: '',
                  colorToken: colorToken,
                  title: title,
                  note: note,
                  tags: tags,
                  isStandalone: true,
                );
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(t.noteSaved)),
            );
          },
        );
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
  final String? targetHighlightId;
  final int? targetParagraphIndex;
  final int highlightJumpToken;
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
    this.targetHighlightId,
    this.targetParagraphIndex,
    this.highlightJumpToken = 0,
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
  final Map<int, String> _paragraphKeyHint = {};
  final Map<String, ({int paragraphIndex, int startInRaw, int endInRaw})>
      _segmentMeta = {};

  List<GestureRecognizer> _activeRecognizers = [];
  Timer? _persistDebounce;
  Timer? _flashTimer;
  bool _restored = false;
  String? _focusedBlockKey;
  String? _flashingHighlightId;
  int _lastJumpToken = -1;
  int _lastHighlightJumpToken = -1;

  String _selectedText = '';
  int? _lastPointerParagraphIndex;
  int _lastPointerSegStart = 0;
  String _lastHighlightColor = 'amber';

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_handleScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (widget.targetHighlightId != null &&
          widget.targetHighlightId!.isNotEmpty) {
        _scrollToTargetHighlight();
      } else if (widget.highlightQuery != null &&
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
        oldWidget.settings.matnOnlyMode != widget.settings.matnOnlyMode ||
        oldWidget.settings.englishReadingMode !=
            widget.settings.englishReadingMode;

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

    if (oldWidget.highlightJumpToken != widget.highlightJumpToken &&
        widget.targetHighlightId != null &&
        widget.targetHighlightId!.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _scrollToTargetHighlight();
      });
    } else if (oldWidget.matchJumpToken != widget.matchJumpToken ||
        (oldWidget.highlightQuery != widget.highlightQuery &&
            widget.highlightQuery != null &&
            widget.highlightQuery!.trim().isNotEmpty)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _scrollToActiveMatch();
      });
    }
  }

  void _scrollToTargetHighlight() {
    final targetId = widget.targetHighlightId;
    if (!mounted || targetId == null || targetId.isEmpty) return;
    if (_lastHighlightJumpToken == widget.highlightJumpToken &&
        widget.highlightJumpToken != 0) {
      return;
    }
    _lastHighlightJumpToken = widget.highlightJumpToken;
    _restored = true;

    final entry = ref.read(highlightsProvider.notifier).findById(targetId);
    if (entry != null && entry.isStandalone) {
      final key = _segmentKeys['standalone_notes'];
      final ctx = key?.currentContext;
      if (ctx != null) {
        Scrollable.ensureVisible(
          ctx,
          alignment: 0.15,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
        );
      }
      return;
    }

    String? targetKeyId;
    final pIdx = entry?.paragraphIndex ?? widget.targetParagraphIndex;
    if (entry != null && entry.hasSpan && pIdx != null) {
      for (final item in _segmentMeta.entries) {
        final m = item.value;
        if (m.paragraphIndex == pIdx &&
            entry.endOffset! > m.startInRaw &&
            entry.startOffset! < m.endInRaw) {
          targetKeyId = item.key;
          break;
        }
      }
    }
    targetKeyId ??= pIdx != null ? _paragraphKeyHint[pIdx] : null;
    if (targetKeyId == null) return;

    final targetContext = _segmentKeys[targetKeyId]?.currentContext;
    if (targetContext != null) {
      Scrollable.ensureVisible(
        targetContext,
        alignment: 0.25,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );
    }

    _flashTimer?.cancel();
    setState(() => _flashingHighlightId = targetId);
    _flashTimer = Timer(const Duration(milliseconds: 1500), () {
      if (mounted && _flashingHighlightId == targetId) {
        setState(() => _flashingHighlightId = null);
      }
    });
  }

  void _scrollToActiveMatch() {
    if (!mounted || _matchKeysOrdered.isEmpty) return;
    if (_lastJumpToken == widget.matchJumpToken && widget.matchJumpToken != 0) {
      return;
    }
    _lastJumpToken = widget.matchJumpToken;
    final idx = widget.activeMatchIndex.clamp(0, _matchKeysOrdered.length - 1);
    final keyId = _matchKeysOrdered[idx];
    final targetContext = _segmentKeys[keyId]?.currentContext;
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

  void _scheduleDisposeRecognizers(List<GestureRecognizer> old) {
    if (old.isEmpty) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      for (final r in old) {
        r.dispose();
      }
    });
  }

  @override
  void dispose() {
    _persistDebounce?.cancel();
    _flashTimer?.cancel();
    for (final r in _activeRecognizers) {
      r.dispose();
    }
    _activeRecognizers.clear();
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

  ({int paragraphIndex, int start, int end, String rawQuote})?
      _locateSelectedPhrase(String selected) {
    final cleaned = selected.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (cleaned.isEmpty) return null;
    final paras = widget.chapter.paragraphs;

    // 1. Try the paragraph where the user started pressing first (handles repeated words!).
    if (_lastPointerParagraphIndex != null &&
        _lastPointerParagraphIndex! >= 0 &&
        _lastPointerParagraphIndex! < paras.length) {
      final pIdx = _lastPointerParagraphIndex!;
      final raw = paras[pIdx];
      final span = ArabicTextUtils.findPhraseOffsets(
        raw,
        cleaned,
        hintStart: _lastPointerSegStart,
      );
      if (span != null) {
        return (
          paragraphIndex: pIdx,
          start: span.$1,
          end: span.$2,
          rawQuote: raw.substring(span.$1, span.$2),
        );
      }
    }

    // 2. Fallback scan across all paragraphs in this chapter.
    for (int i = 0; i < paras.length; i++) {
      if (i == _lastPointerParagraphIndex) continue;
      final raw = paras[i];
      final span = ArabicTextUtils.findPhraseOffsets(raw, cleaned);
      if (span != null) {
        return (
          paragraphIndex: i,
          start: span.$1,
          end: span.$2,
          rawQuote: raw.substring(span.$1, span.$2),
        );
      }
    }
    return null;
  }

  void _handleSelectionHighlight(
    SelectableRegionState selectableState,
    AppStrings strings, {
    required bool openSheet,
  }) {
    final rawSelected = _selectedText.trim();
    selectableState.hideToolbar();
    if (rawSelected.isEmpty) return;
    final loc = _locateSelectedPhrase(rawSelected);
    selectableState.clearSelection();

    final pIdx = loc?.paragraphIndex ?? _lastPointerParagraphIndex ?? 0;
    final quote = loc?.rawQuote ?? rawSelected;
    final startOff = loc?.start;
    final endOff = loc?.end;

    if (!openSheet) {
      final saved = ref.read(highlightsProvider.notifier).saveHighlight(
            chapterIndex: widget.chapter.index,
            paragraphIndex: pIdx,
            startOffset: startOff,
            endOffset: endOff,
            text: quote,
            colorToken: _lastHighlightColor,
          );
      HapticFeedback.selectionClick();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(strings.highlightSaved),
          action: SnackBarAction(
            label: strings.editLabel,
            onPressed: () {
              if (mounted) _openEditSheet(saved, strings);
            },
          ),
        ),
      );
      return;
    }

    _openNewSpanSheet(
      paragraphIndex: pIdx,
      startOffset: startOff,
      endOffset: endOff,
      quote: quote,
      strings: strings,
    );
  }

  void _openNewSpanSheet({
    required int paragraphIndex,
    int? startOffset,
    int? endOffset,
    required String quote,
    required AppStrings strings,
  }) {
    HapticFeedback.selectionClick();
    showAnnotationSheet(
      context: context,
      chapter: widget.chapter,
      isStandalone: false,
      quoteText: quote,
      onSave: ({
        required String colorToken,
        String? title,
        String? note,
        required List<String> tags,
      }) {
        _lastHighlightColor = colorToken;
        ref.read(highlightsProvider.notifier).saveHighlight(
              chapterIndex: widget.chapter.index,
              paragraphIndex: paragraphIndex,
              startOffset: startOffset,
              endOffset: endOffset,
              text: quote,
              colorToken: colorToken,
              note: note,
              tags: tags,
            );
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(strings.highlightSaved)),
        );
      },
    );
  }

  void _openEditSheet(HighlightEntry existing, AppStrings strings) {
    HapticFeedback.selectionClick();
    showAnnotationSheet(
      context: context,
      chapter: widget.chapter,
      isStandalone: existing.isStandalone,
      quoteText: existing.text,
      existing: existing,
      onSave: ({
        required String colorToken,
        String? title,
        String? note,
        required List<String> tags,
      }) {
        _lastHighlightColor = colorToken;
        ref.read(highlightsProvider.notifier).saveHighlight(
              id: existing.id,
              chapterIndex: existing.chapterIndex,
              paragraphIndex: existing.paragraphIndex,
              startOffset: existing.startOffset,
              endOffset: existing.endOffset,
              text: existing.text,
              colorToken: colorToken,
              title: title,
              note: note,
              tags: tags,
              isStandalone: existing.isStandalone,
            );
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(strings.noteSaved)),
        );
      },
      onDelete: () {
        final list = ref.read(highlightsProvider);
        final idx = list.indexWhere((e) => e.id == existing.id);
        ref.read(highlightsProvider.notifier).deleteById(existing.id);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(strings.highlightRemoved),
            action: SnackBarAction(
              label: strings.undo,
              onPressed: () => ref
                  .read(highlightsProvider.notifier)
                  .restoreEntry(existing, atIndex: idx < 0 ? 0 : idx),
            ),
          ),
        );
      },
    );
  }

  void _openWordLookup({
    required String word,
    required StudyResources resources,
    required int paragraphIndex,
    required int segStartInRaw,
    required String rawParagraph,
    required String blockKeyId,
    required AppStrings strings,
  }) {
    if (widget.settings.focusRulerMode) {
      setState(() => _focusedBlockKey = blockKeyId);
    }
    final cleaned = ArabicTextUtils.cleanWordForLookup(word);
    if (cleaned.isEmpty) return;
    final result = resources.lookupWord(cleaned);
    showWordLookupSheet(
      context: context,
      result: result,
      chapter: widget.chapter,
      onHighlightWord: () {
        final span = ArabicTextUtils.findPhraseOffsets(
          rawParagraph,
          cleaned,
          hintStart: segStartInRaw,
        );
        _openNewSpanSheet(
          paragraphIndex: paragraphIndex,
          startOffset: span?.$1,
          endOffset: span?.$2,
          quote:
              span != null ? rawParagraph.substring(span.$1, span.$2) : cleaned,
          strings: strings,
        );
      },
      onOpenChapterById: (chapterId) {
        final targetIdx = chapterId - 1;
        if (targetIdx >= 0 && targetIdx < widget.allChapters.length) {
          widget.onNavigateChapter(targetIdx);
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = widget.settings;
    final t = widget.strings;
    final ch = widget.chapter;
    final part = BookCatalog.partForChapterId(ch.id);
    final highlights = ref.watch(highlightsProvider);
    final studyResources =
        ref.watch(studyResourcesProvider).valueOrNull ?? const StudyResources();
    final isCompleted =
        ref.watch(readingProgressProvider).completedChapters.contains(ch.index);
    final useAr = s.useArabicNumerals;

    // Safely swap gesture recognizers so old ones dispose after this frame commits.
    final prevRecognizers = _activeRecognizers;
    _activeRecognizers = <GestureRecognizer>[];
    _scheduleDisposeRecognizers(prevRecognizers);

    final chapterHighlights = highlights
        .where((h) => !h.isStandalone && h.chapterIndex == ch.index)
        .toList(growable: false);
    final standaloneNotes = highlights
        .where((h) => h.isStandalone && h.chapterIndex == ch.index)
        .toList(growable: false);

    final matnParas = ch.matnParagraphs;
    final sharhParas = ch.sharhParagraphs;
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;

    final normQuery = widget.highlightQuery == null
        ? ''
        : ArabicTextUtils.normalizeForSearch(widget.highlightQuery!).trim();
    _matchKeysOrdered.clear();
    _paragraphKeyHint.clear();
    _segmentMeta.clear();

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
      _paragraphKeyHint[i] = keyId;
      _segmentMeta[keyId] = (
        paragraphIndex: i,
        startInRaw: 0,
        endInRaw: raw.length,
      );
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
            : [
                TextSegment(
                  kind: TextSegmentKind.prose,
                  text: raw,
                  startInRaw: 0,
                  endInRaw: raw.length,
                ),
              ];
        for (int k = 0; k < segs.length; k++) {
          final keyId = 's_${pIdx}_$k';
          if (k == 0) _paragraphKeyHint[pIdx] = keyId;
          _segmentMeta[keyId] = (
            paragraphIndex: pIdx,
            startInRaw: segs[k].startInRaw,
            endInRaw: segs[k].endInRaw,
          );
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

    final showEnglish = s.englishReadingMode != EnglishReadingMode.arabicOnly;
    final chapterHasPilotTranslation = showEnglish &&
        List.generate(
          ch.paragraphs.length,
          (i) => studyResources.translationFor(ch.index, i) != null,
        ).any((e) => e);

    return SelectionArea(
      onSelectionChanged: (content) {
        _selectedText = content?.plainText ?? '';
      },
      contextMenuBuilder: (ctx, selectableState) {
        final items = List<ContextMenuButtonItem>.from(
          selectableState.contextMenuButtonItems,
        );
        final trimmed = _selectedText.trim();
        if (trimmed.isNotEmpty) {
          final wordCount = trimmed.split(RegExp(r'\s+')).length;
          items.insert(
            0,
            ContextMenuButtonItem(
              label: t.highlightAction,
              onPressed: () => _handleSelectionHighlight(
                selectableState,
                t,
                openSheet: false,
              ),
            ),
          );
          items.insert(
            1,
            ContextMenuButtonItem(
              label: t.addNoteAction,
              onPressed: () => _handleSelectionHighlight(
                selectableState,
                t,
                openSheet: true,
              ),
            ),
          );
          if (wordCount <= 3) {
            items.insert(
              2,
              ContextMenuButtonItem(
                label: t.lookupAction,
                onPressed: () {
                  final word = trimmed;
                  selectableState.hideToolbar();
                  selectableState.clearSelection();
                  final pIdx = _lastPointerParagraphIndex ?? 0;
                  final rawP =
                      pIdx < ch.paragraphs.length ? ch.paragraphs[pIdx] : '';
                  _openWordLookup(
                    word: word,
                    resources: studyResources,
                    paragraphIndex: pIdx,
                    segStartInRaw: _lastPointerSegStart,
                    rawParagraph: rawP,
                    blockKeyId: _paragraphKeyHint[pIdx] ?? 'm_0',
                    strings: t,
                  );
                },
              ),
            );
          }
          items.add(
            ContextMenuButtonItem(
              label: t.copyWithCitation,
              onPressed: () {
                final citation = ArabicTextUtils.formatCitation(
                  quote: trimmed,
                  chapterTitle: ch.title,
                );
                Clipboard.setData(ClipboardData(text: citation));
                selectableState.hideToolbar();
                selectableState.clearSelection();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(t.copiedWithCitation)),
                );
              },
            ),
          );
        }
        return AdaptiveTextSelectionToolbar.buttonItems(
          anchors: selectableState.contextMenuAnchors,
          buttonItems: items,
        );
      },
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
                      if (t.isEn) ...[
                        const SizedBox(height: 6),
                        Text(
                          t.chapterTitle(ch),
                          textDirection: TextDirection.ltr,
                          style: TextStyle(
                            fontFamily: AppTypography.uiFont,
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                            color: p.inkMuted,
                            height: 1.35,
                          ),
                        ),
                      ],
                      const SizedBox(height: 18),
                      Divider(color: p.divider, height: 1, thickness: 0.6),
                      const SizedBox(height: 16),
                      if (showEnglish)
                        SelectionContainer.disabled(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              InlineTranslationBar(
                                mode: s.englishReadingMode,
                                strings: t,
                                onModeChanged: (mode) => ref
                                    .read(readerSettingsProvider.notifier)
                                    .setEnglishReadingMode(mode),
                                onDraftInfoTap: () {
                                  ScaffoldMessenger.of(context)
                                    ..hideCurrentSnackBar()
                                    ..showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          '${t.aiDraftBadge}\n${t.pilotCoverageNote}',
                                        ),
                                        duration: const Duration(seconds: 4),
                                      ),
                                    );
                                },
                                onClose: () => ref
                                    .read(readerSettingsProvider.notifier)
                                    .setEnglishReadingMode(
                                      EnglishReadingMode.arabicOnly,
                                    ),
                              ),
                              if (!chapterHasPilotTranslation)
                                PilotCoverageNotice(strings: t),
                            ],
                          ),
                        ),
                      if (standaloneNotes.isNotEmpty)
                        SelectionContainer.disabled(
                          child: _buildStandaloneNotesCard(
                            key: _keyFor('standalone_notes'),
                            p: p,
                            t: t,
                            notes: standaloneNotes,
                          ),
                        ),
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
                          labelDirection: t.lang.textDirection,
                          children: [
                            for (final item in renderedMatn)
                              _buildBlock(
                                keyId: item.keyId,
                                paragraphIndex: item.paragraphIndex,
                                rawParagraph: item.rawText,
                                segStartInRaw: 0,
                                segEndInRaw: item.rawText.length,
                                displaySource: item.rawText,
                                kind: TextSegmentKind.prose,
                                isMatn: true,
                                isLastSegmentOfParagraph: true,
                                isActiveMatch: item.keyId == activeKeyId,
                                strings: t,
                                chapterHighlights: chapterHighlights,
                                studyResources: studyResources,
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
                              segStartInRaw: para.segments[k].startInRaw,
                              segEndInRaw: para.segments[k].endInRaw,
                              displaySource: para.segments[k].text,
                              kind: para.segments[k].kind,
                              isMatn: false,
                              isLastSegmentOfParagraph:
                                  k == para.segments.length - 1,
                              isActiveMatch:
                                  's_${para.paragraphIndex}_$k' == activeKeyId,
                              strings: t,
                              chapterHighlights: chapterHighlights,
                              studyResources: studyResources,
                            ),
                      ],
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

  Widget _buildStandaloneNotesCard({
    required Key key,
    required AgyPalette p,
    required AppStrings t,
    required List<HighlightEntry> notes,
  }) {
    return Container(
      key: key,
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: p.border, width: 0.8),
      ),
      child: Directionality(
        textDirection: t.lang.textDirection,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.sticky_note_2_outlined, size: 14, color: p.inkMuted),
                const SizedBox(width: 6),
                Text(
                  t.chapterNotesSection,
                  style: TextStyle(
                    fontFamily: AppTypography.uiFont,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: p.inkMuted,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            for (final n in notes)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Material(
                  color: p.surfaceElevated,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(9),
                    side: BorderSide(color: p.border, width: 0.75),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => _openEditSheet(n, t),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 5),
                            child: AgyStatusDot(
                              color: p.highlightSwatchFor(n.colorToken),
                              size: 6.5,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (n.title != null && n.title!.isNotEmpty)
                                  Text(
                                    n.title!,
                                    style: TextStyle(
                                      fontFamily: AppTypography.uiFont,
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                      color: p.ink,
                                    ),
                                  ),
                                if (n.hasNote)
                                  Text(
                                    n.note!,
                                    maxLines: 3,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontFamily: AppTypography.uiFont,
                                      fontSize: 12,
                                      color: p.inkMuted,
                                      height: 1.45,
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
          ],
        ),
      ),
    );
  }

  Widget _buildBlock({
    required String keyId,
    required int paragraphIndex,
    required String rawParagraph,
    required int segStartInRaw,
    required int segEndInRaw,
    required String displaySource,
    required TextSegmentKind kind,
    required bool isMatn,
    required bool isLastSegmentOfParagraph,
    required bool isActiveMatch,
    required AppStrings strings,
    required List<HighlightEntry> chapterHighlights,
    required StudyResources studyResources,
  }) {
    final p = context.palette;
    final s = widget.settings;
    final display = _displayText(displaySource);

    final paraHighlights = chapterHighlights
        .where((h) => h.paragraphIndex == paragraphIndex)
        .toList(growable: false);
    final legacyHighlight = paraHighlights.cast<HighlightEntry?>().firstWhere(
          (h) => h != null && h.isLegacyFullParagraph,
          orElse: () => null,
        );
    final spanEntries =
        paraHighlights.where((h) => h.hasSpan).toList(growable: false);

    final projected = HighlightSpanBuilder.projectToDisplay(
      rawParagraph: rawParagraph,
      segStartInRaw: segStartInRaw,
      segEndInRaw: segEndInRaw,
      showTashkeel: s.showTashkeel,
      highlights: spanEntries,
    );

    final notesForSegment = <HighlightEntry>[
      for (final r in projected)
        if (r.entry.hasNote) r.entry,
      if (isLastSegmentOfParagraph &&
          legacyHighlight != null &&
          legacyHighlight.hasNote)
        legacyHighlight,
    ];
    final seenNoteIds = <String>{};
    final uniqueNotes = notesForSegment
        .where((e) => seenNoteIds.add(e.id))
        .toList(growable: false);

    final translation = s.englishReadingMode == EnglishReadingMode.arabicOnly
        ? null
        : studyResources.translationFor(widget.chapter.index, paragraphIndex);
    final useWbwForParagraph =
        s.englishReadingMode == EnglishReadingMode.wordByWord &&
            translation != null &&
            translation.wordGlosses.isNotEmpty;

    final isQuestionOrAnswer = !isMatn &&
        (kind == TextSegmentKind.question || kind == TextSegmentKind.answer);
    final isCitationOrVerse = !isMatn &&
        (kind == TextSegmentKind.citation || kind == TextSegmentKind.verse);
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

    // When Word-by-Word is active on a translated paragraph, render the interlinear
    // view once on the first segment and skip duplicate sibling segment bodies.
    if (useWbwForParagraph && segStartInRaw > 0) {
      return const SizedBox.shrink();
    }

    Widget textWidget;
    if (useWbwForParagraph) {
      textWidget = SelectionContainer.disabled(
        child: WordByWordInterlinearView(
          pairs: translation.wordGlosses,
          smoothEnglish: translation.english,
          fontFamily: s.fontFamily,
          fontSize: s.fontSize,
          showTashkeel: s.showTashkeel,
          isMatn: isMatn,
          resources: studyResources,
          strings: strings,
          searchQuery: widget.highlightQuery,
          isActiveSearchMatch: isActiveMatch,
          onTapWord: (word) => _openWordLookup(
            word: word,
            resources: studyResources,
            paragraphIndex: paragraphIndex,
            segStartInRaw: 0,
            rawParagraph: rawParagraph,
            blockKeyId: keyId,
            strings: strings,
          ),
        ),
      );
    } else {
      final spans = HighlightSpanBuilder.build(
        displayText: display,
        baseStyle: baseStyle,
        palette: p,
        userRanges: projected,
        searchQuery: widget.highlightQuery,
        isActiveSearchMatch: isActiveMatch,
        flashingHighlightId: _flashingHighlightId,
        enableWordTap: s.tapWordLookup,
        onWordTap: (word, _) => _openWordLookup(
          word: word,
          resources: studyResources,
          paragraphIndex: paragraphIndex,
          segStartInRaw: segStartInRaw,
          rawParagraph: rawParagraph,
          blockKeyId: keyId,
          strings: strings,
        ),
        onHighlightTap: (entry) => _openEditSheet(entry, strings),
        recognizersOut: _activeRecognizers,
      );
      textWidget = Text.rich(
        TextSpan(children: spans),
        textAlign: textAlign,
      );
    }

    String? cueLabel;
    if (!isMatn && !useWbwForParagraph) {
      switch (kind) {
        case TextSegmentKind.question:
          cueLabel = strings.questionCueLabel;
          break;
        case TextSegmentKind.answer:
          cueLabel = strings.answerCueLabel;
          break;
        case TextSegmentKind.note:
          cueLabel = strings.noteCueLabel;
          break;
        case TextSegmentKind.citation:
        case TextSegmentKind.verse:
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
                  fontWeight: FontWeight.w500,
                  color: p.inkSubtle,
                ),
              ),
            ),
          ),
        textWidget,
      ],
    );

    if (legacyHighlight != null) {
      final isFlashing = legacyHighlight.id == _flashingHighlightId;
      content = Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isFlashing
              ? p.accent.withValues(alpha: 0.24)
              : p.highlightColorFor(legacyHighlight.colorToken),
          borderRadius: BorderRadius.circular(10),
        ),
        child: content,
      );
    } else if (!useWbwForParagraph && isNote) {
      content = Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: p.surface.withValues(alpha: 0.72),
          borderRadius: BorderRadius.circular(10),
        ),
        child: content,
      );
    } else if (!useWbwForParagraph && isQuestionOrAnswer) {
      content = Padding(
        padding: const EdgeInsets.only(right: 12),
        child: content,
      );
    } else if (!useWbwForParagraph && isCitationOrVerse) {
      content = Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: content,
      );
    }

    return Padding(
      key: _keyFor(keyId),
      padding: EdgeInsets.only(top: topGap, bottom: bottomGap),
      child: Listener(
        onPointerDown: (_) {
          _lastPointerParagraphIndex = paragraphIndex;
          _lastPointerSegStart = segStartInRaw;
        },
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 180),
          opacity: opacity,
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: s.focusRulerMode
                ? () => setState(() => _focusedBlockKey = keyId)
                : null,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                content,
                if (s.englishReadingMode == EnglishReadingMode.parallel &&
                    isLastSegmentOfParagraph &&
                    translation != null &&
                    translation.english.isNotEmpty)
                  SelectionContainer.disabled(
                    child: ParallelEnglishBlock(
                      englishText: translation.english,
                      isMatn: isMatn,
                      matnLabel: strings.matnLabel,
                    ),
                  ),
                if (uniqueNotes.isNotEmpty)
                  SelectionContainer.disabled(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Column(
                        children: [
                          for (final noteEntry in uniqueNotes)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 5),
                              child: Directionality(
                                textDirection: strings.lang.textDirection,
                                child: Material(
                                  color: p.surfaceElevated,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    side: BorderSide(
                                      color: p.divider,
                                      width: 0.6,
                                    ),
                                  ),
                                  clipBehavior: Clip.antiAlias,
                                  child: InkWell(
                                    onTap: () =>
                                        _openEditSheet(noteEntry, strings),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 8,
                                      ),
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Padding(
                                            padding:
                                                const EdgeInsets.only(top: 6),
                                            child: AgyStatusDot(
                                              color: p.highlightSwatchFor(
                                                noteEntry.colorToken,
                                              ),
                                              size: 6,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              noteEntry.note!,
                                              style: TextStyle(
                                                fontFamily:
                                                    AppTypography.uiFont,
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
                            ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
