import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design/app_colors.dart';
import '../../core/design/app_typography.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/utils/arabic_text_utils.dart';
import '../../core/widgets/agy_primitives.dart';
import '../../data/book_catalog.dart';
import '../../data/models/book_models.dart';
import '../../state/providers.dart';

/// Minimal Antigravity-style Library screen with Bookmarks (with Undo),
/// Highlights & Notes (with copy citation), and Progress + Recently Read History.
class LibraryScreen extends ConsumerStatefulWidget {
  final int initialTab;
  final void Function(int chapterIndex, {String? highlightQuery}) onOpenChapter;

  const LibraryScreen({
    super.key,
    this.initialTab = 0,
    required this.onOpenChapter,
  });

  @override
  ConsumerState<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends ConsumerState<LibraryScreen> {
  late int _tabIndex;

  @override
  void initState() {
    super.initState();
    _tabIndex = widget.initialTab.clamp(0, 2);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final t = ref.watch(appStringsProvider);
    final chaptersAsync = ref.watch(chaptersProvider);
    final useAr = ref.watch(readerSettingsProvider).useArabicNumerals;

    return Scaffold(
      backgroundColor: p.canvas,
      body: SafeArea(
        bottom: false,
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
                  Text(
                    t.library,
                    style: TextStyle(
                      fontFamily: AppTypography.uiFont,
                      fontSize: 16.5,
                      fontWeight: FontWeight.w600,
                      color: p.ink,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
              child: AgySegmentedToggle<int>(
                value: _tabIndex,
                items: [
                  (0, t.tabBookmarks),
                  (1, t.tabHighlights),
                  (2, t.tabProgress),
                ],
                onChanged: (idx) => setState(() => _tabIndex = idx),
              ),
            ),
            Divider(height: 0.75, color: p.divider),
            Expanded(
              child: chaptersAsync.when(
                loading: () => const AgyLoadingState(),
                error: (_, __) => AgyEmptyState(
                  icon: Icons.error_outline_rounded,
                  title: t.loadErrorTitle,
                  message: t.loadBookErrorBody,
                  actionLabel: t.retry,
                  onAction: () => ref.invalidate(chaptersProvider),
                ),
                data: (chapters) {
                  if (_tabIndex == 0) {
                    return _bookmarksView(chapters, useAr, t);
                  }
                  if (_tabIndex == 1) {
                    return _highlightsView(chapters, useAr, t);
                  }
                  return _progressView(chapters, useAr, t);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bookmarksView(
    List<BookChapter> chapters,
    bool useAr,
    AppStrings t,
  ) {
    final p = context.palette;
    final bookmarks = ref
        .watch(bookmarksProvider)
        .where((bm) => bm.chapterIndex >= 0 && bm.chapterIndex < chapters.length)
        .toList();
    if (bookmarks.isEmpty) {
      return AgyEmptyState(
        icon: Icons.bookmark_outline_rounded,
        title: t.emptyBookmarksTitle,
        message: t.emptyBookmarksBody,
      );
    }

    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    return Scrollbar(
      child: ListView(
        padding: EdgeInsets.fromLTRB(16, 16, 16, bottomInset + 24),
        children: [
          AgyGroupedCard(
            color: p.surface,
            children: bookmarks.map((bm) {
              final ch = chapters[bm.chapterIndex];
              return ListTile(
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                leading: AgyStatusDot(color: p.dotOrange, size: 7),
                title: Text(
                  ch.title,
                  textDirection: TextDirection.rtl,
                  textAlign: Directionality.of(context) == TextDirection.ltr
                      ? TextAlign.left
                      : TextAlign.right,
                  style: TextStyle(
                    fontFamily: AppTypography.uiFont,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w500,
                    color: p.ink,
                  ),
                ),
                subtitle: Text(
                  '${t.chapterLabel(ch.id, useArabicIndic: useAr)} · ${t.formatRelativeDate(bm.createdAt, useArabicIndic: useAr)}',
                  style: TextStyle(
                    fontFamily: AppTypography.uiFont,
                    fontSize: 12,
                    color: p.inkMuted,
                  ),
                ),
                trailing: IconButton(
                  tooltip: t.remove,
                  onPressed: () {
                    ref.read(bookmarksProvider.notifier).removeAt(ch.index);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(t.bookmarkRemoved),
                        action: SnackBarAction(
                          label: t.undo,
                          onPressed: () => ref
                              .read(bookmarksProvider.notifier)
                              .restoreBookmark(bm),
                        ),
                      ),
                    );
                  },
                  icon: Icon(Icons.close_rounded, size: 18, color: p.inkSubtle),
                ),
                onTap: () => widget.onOpenChapter(ch.index),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _highlightsView(
    List<BookChapter> chapters,
    bool useAr,
    AppStrings t,
  ) {
    final p = context.palette;
    final items = ref
        .watch(highlightsProvider)
        .where((h) => h.chapterIndex >= 0 && h.chapterIndex < chapters.length)
        .toList();
    if (items.isEmpty) {
      return AgyEmptyState(
        icon: Icons.border_color_outlined,
        title: t.emptyHighlightsTitle,
        message: t.emptyHighlightsBody,
      );
    }

    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    return Scrollbar(
      child: ListView(
        padding: EdgeInsets.fromLTRB(16, 16, 16, bottomInset + 24),
        children: [
          AgyGroupedCard(
            color: p.surface,
            children: items.map((h) {
              final ch = chapters[h.chapterIndex];
              return InkWell(
                onTap: () => widget.onOpenChapter(ch.index),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          AgyStatusDot(
                            color: p.highlightSwatchFor(h.colorToken),
                            size: 7,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              ch.title,
                              textDirection: TextDirection.rtl,
                              textAlign: Directionality.of(context) ==
                                      TextDirection.ltr
                                  ? TextAlign.left
                                  : TextAlign.right,
                              style: TextStyle(
                                fontFamily: AppTypography.uiFont,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: p.ink,
                              ),
                            ),
                          ),
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            tooltip: t.copyWithCitation,
                            icon: Icon(
                              Icons.copy_rounded,
                              size: 16,
                              color: p.inkMuted,
                            ),
                            onPressed: () {
                              Clipboard.setData(
                                ClipboardData(
                                  text: ArabicTextUtils.formatCitation(
                                    quote: h.text,
                                    chapterTitle: ch.title,
                                  ),
                                ),
                              );
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(t.copiedWithCitation)),
                              );
                            },
                          ),
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            tooltip: t.delete,
                            icon: Icon(
                              Icons.delete_outline_rounded,
                              size: 17,
                              color: p.inkSubtle,
                            ),
                            onPressed: () => ref
                                .read(highlightsProvider.notifier)
                                .deleteById(h.id),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        h.text,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        textDirection: TextDirection.rtl,
                        style: TextStyle(
                          fontFamily: AppTypography.classicReadingFont,
                          fontSize: 15,
                          color: p.inkMuted,
                          height: 1.65,
                        ),
                      ),
                      if (h.note != null && h.note!.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(
                          h.note!,
                          style: TextStyle(
                            fontFamily: AppTypography.uiFont,
                            fontSize: 12.5,
                            color: p.ink,
                          ),
                        ),
                      ],
                      const SizedBox(height: 4),
                      Text(
                        t.formatRelativeDate(
                          h.createdAt,
                          useArabicIndic: useAr,
                        ),
                        style: TextStyle(
                          fontFamily: AppTypography.uiFont,
                          fontSize: 11,
                          color: p.inkSubtle,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _progressView(
    List<BookChapter> chapters,
    bool useAr,
    AppStrings t,
  ) {
    final p = context.palette;
    final progress = ref.watch(readingProgressProvider);
    final history = ref
        .watch(readingHistoryProvider)
        .where((e) => e.chapterIndex >= 0 && e.chapterIndex < chapters.length)
        .toList();
    final done = progress.completedChapters.length;
    final total = chapters.length;
    final pct = total == 0 ? 0.0 : (done / total).clamp(0.0, 1.0);
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;

    return Scrollbar(
      child: ListView(
        padding: EdgeInsets.fromLTRB(16, 16, 16, bottomInset + 24),
        children: [
          AgyGroupedCard(
            color: p.surface,
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Text(
                          t.formatPercent(
                            (pct * 100).round(),
                            useArabicIndic: useAr,
                          ),
                          style: TextStyle(
                            fontFamily: AppTypography.uiFont,
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            color: p.ink,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            t.formatCompletedChaptersSentence(
                              done,
                              total,
                              useArabicIndic: useAr,
                            ),
                            style: TextStyle(
                              fontFamily: AppTypography.uiFont,
                              fontSize: 13.5,
                              color: p.inkMuted,
                            ),
                          ),
                        ),
                        if (done > 0 || history.isNotEmpty)
                          TextButton(
                            onPressed: () => _confirmReset(t),
                            child: Text(t.resetProgressAction),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: pct,
                        minHeight: 4,
                        backgroundColor: p.border,
                        color: p.accent,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (history.isNotEmpty) ...[
            AgySectionLabel(t.recentlyRead),
            AgyGroupedCard(
              color: p.surface,
              children: history.take(10).map((entry) {
                final ch = chapters[entry.chapterIndex];
                final isDone =
                    progress.completedChapters.contains(entry.chapterIndex);
                return ListTile(
                  dense: true,
                  leading: AgyStatusDot(
                    color: isDone ? p.dotGreen : p.dotBlue,
                    size: 6.5,
                  ),
                  title: Text(
                    ch.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textDirection: TextDirection.rtl,
                    textAlign: Directionality.of(context) == TextDirection.ltr
                        ? TextAlign.left
                        : TextAlign.right,
                    style: TextStyle(
                      fontFamily: AppTypography.uiFont,
                      fontSize: 14,
                      color: p.ink,
                    ),
                  ),
                  subtitle: Text(
                    '${t.formatRelativeDate(entry.visitedAt, useArabicIndic: useAr)} · ${t.formatPercent((entry.progress * 100).round(), useArabicIndic: useAr)}',
                    style: TextStyle(
                      fontFamily: AppTypography.uiFont,
                      fontSize: 11.5,
                      color: p.inkMuted,
                    ),
                  ),
                  trailing: Icon(
                    Icons.chevron_right_rounded,
                    size: 18,
                    color: p.inkSubtle,
                  ),
                  onTap: () => widget.onOpenChapter(ch.index),
                );
              }).toList(),
            ),
          ],
          AgySectionLabel(t.bookParts),
          AgyGroupedCard(
            color: p.surface,
            children: BookCatalog.parts.map((part) {
              final partCh = chapters
                  .where((c) => c.meta.partNumber == part.number)
                  .toList();
              final partDone = partCh
                  .where((c) => progress.completedChapters.contains(c.index))
                  .length;
              return Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        t.partTitle(part),
                        style: TextStyle(
                          fontFamily: AppTypography.uiFont,
                          fontSize: 13.5,
                          color: p.ink,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      '${ArabicTextUtils.formatNumber(partDone, useArabicIndic: useAr)} / ${ArabicTextUtils.formatNumber(partCh.length, useArabicIndic: useAr)}',
                      style: TextStyle(
                        fontFamily: AppTypography.uiFont,
                        fontSize: 12,
                        color: p.inkMuted,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmReset(AppStrings t) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(t.resetProgressTitle),
        content: Text(t.resetProgressBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(t.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(t.resetProgressAction),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      ref.read(readingProgressProvider.notifier).resetProgress();
      ref.read(readingHistoryProvider.notifier).clear();
    }
  }
}
