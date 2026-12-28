import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design/app_colors.dart';
import '../../core/design/app_typography.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/utils/arabic_text_utils.dart';
import '../../core/widgets/agy_primitives.dart';
import '../../data/book_catalog.dart';
import '../../data/models/book_models.dart';
import '../../state/providers.dart';
import '../chapters/agy_parts_sheet.dart';

enum _HomeReadFilter { all, unread, completed, bookmarked }

/// Pure Antigravity Mobile-style Home dashboard with bilingual Arabic/English chrome:
/// - Top bar: QatrDropMark + scope switcher pill + trailing `(Filter | Settings)` capsule
/// - Flat monochrome typographic chapter rows grouped by part with tiny status dots
/// - Floating bottom search pill + circular Library/Bookmarks button
class HomeScreen extends ConsumerStatefulWidget {
  final void Function(int chapterIndex, {String? highlightQuery, bool matnOnly})
      onOpenChapter;
  final int? activeChapterIndex;
  final VoidCallback onOpenSearch;
  final VoidCallback onOpenSettings;
  final ValueChanged<int> onOpenLibraryTab;

  const HomeScreen({
    super.key,
    required this.onOpenChapter,
    this.activeChapterIndex,
    required this.onOpenSearch,
    required this.onOpenSettings,
    required this.onOpenLibraryTab,
  });

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  /// `null` = all parts, `1..10` = specific part, `-4` = matn-only chapters
  int? _selectedScope;
  _HomeReadFilter _readFilter = _HomeReadFilter.all;
  final Set<int> _collapsedParts = {};

  String _scopeLabel(AppStrings s) {
    if (_selectedScope == null) return s.allParts;
    if (_selectedScope == -4) return s.matnOnlyLabel;
    return s.partTitle(BookCatalog.partByNumber(_selectedScope!));
  }

  int get _activeFilterCount => _readFilter == _HomeReadFilter.all ? 0 : 1;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = ref.watch(appStringsProvider);
    final chaptersAsync = ref.watch(chaptersProvider);
    final progress = ref.watch(readingProgressProvider);
    final bookmarks = ref.watch(bookmarksProvider);
    final history = ref.watch(readingHistoryProvider);
    final useAr = ref.watch(readerSettingsProvider).useArabicNumerals;
    final bookmarkedSet = bookmarks.map((b) => b.chapterIndex).toSet();

    return ColoredBox(
      color: p.canvas,
      child: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            Column(
              children: [
                // Top Bar — exact Antigravity Mobile header
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
                  child: Row(
                    children: [
                      const QatrDropMark(size: 22),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: Material(
                            color: p.surfaceElevated,
                            borderRadius: BorderRadius.circular(999),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(999),
                              onTap: () => showAgyPartsSwitcherSheet(
                                context: context,
                                selectedScope: _selectedScope,
                                onSelectScope: (scope) =>
                                    setState(() => _selectedScope = scope),
                                onOpenLibraryBookmarks: () =>
                                    widget.onOpenLibraryTab(0),
                                onOpenLibraryHighlights: () =>
                                    widget.onOpenLibraryTab(1),
                                onOpenLibraryProgress: () =>
                                    widget.onOpenLibraryTab(2),
                              ),
                              child: Container(
                                height: 38,
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 13),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(color: p.border, width: 1),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      _selectedScope == -4
                                          ? Icons.subject_rounded
                                          : Icons.menu_book_outlined,
                                      size: 16,
                                      color: p.inkMuted,
                                    ),
                                    const SizedBox(width: 7),
                                    Flexible(
                                      child: Text(
                                        _scopeLabel(s),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontFamily: AppTypography.uiFont,
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w500,
                                          color: p.ink,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    Icon(
                                      Icons.keyboard_arrow_down_rounded,
                                      size: 18,
                                      color: p.inkMuted,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      // Dual-icon capsule (`Filter | Settings`) pinned to trailing edge
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          AgyActionCapsule(
                            leading: _CapsuleIconButton(
                              icon: Icons.filter_list_rounded,
                              tooltip: s.filter,
                              active: _readFilter != _HomeReadFilter.all,
                              onPressed: () => _showFilterMenu(s),
                            ),
                            trailing: _CapsuleIconButton(
                              icon: Icons.settings_outlined,
                              tooltip: s.settings,
                              onPressed: widget.onOpenSettings,
                            ),
                          ),
                          if (_activeFilterCount > 0)
                            PositionedDirectional(
                              top: -4,
                              start: -2,
                              child: Container(
                                width: 16,
                                height: 16,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: p.dotOrange,
                                  shape: BoxShape.circle,
                                ),
                                child: Text(
                                  ArabicTextUtils.formatNumber(
                                    _activeFilterCount,
                                    useArabicIndic: useAr,
                                  ),
                                  style: const TextStyle(
                                    fontFamily: AppTypography.uiFont,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                    fontFeatures: [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Main Flat Minimal Chapter List
                Expanded(
                  child: chaptersAsync.when(
                    loading: () => const AgyLoadingState(),
                    error: (_, __) => AgyEmptyState(
                      icon: Icons.error_outline_rounded,
                      title: s.loadBookErrorTitle,
                      message: s.loadBookErrorBody,
                      actionLabel: s.retry,
                      onAction: () => ref.invalidate(chaptersProvider),
                    ),
                    data: (chapters) {
                      final lastIdx = progress.lastChapterIndex
                          .clamp(0, chapters.length - 1);
                      final hasResume = history.isNotEmpty ||
                          progress.lastChapterFraction > 0.01;
                      final filtered = chapters.where((c) {
                        if (_selectedScope == -4 && !c.meta.hasMatnBlock) {
                          return false;
                        }
                        if (_selectedScope != null &&
                            _selectedScope! > 0 &&
                            c.meta.partNumber != _selectedScope) {
                          return false;
                        }
                        switch (_readFilter) {
                          case _HomeReadFilter.all:
                            return true;
                          case _HomeReadFilter.unread:
                            return !progress.completedChapters
                                .contains(c.index);
                          case _HomeReadFilter.completed:
                            return progress.completedChapters.contains(c.index);
                          case _HomeReadFilter.bookmarked:
                            return bookmarkedSet.contains(c.index);
                        }
                      }).toList();

                      if (filtered.isEmpty) {
                        return AgyEmptyState(
                          icon: Icons.filter_alt_off_outlined,
                          title: s.noMatchingChaptersTitle,
                          message: s.noMatchingChaptersBody,
                          actionLabel: s.showAll,
                          onAction: () => setState(() {
                            _readFilter = _HomeReadFilter.all;
                            _selectedScope = null;
                          }),
                        );
                      }

                      // Group chapters by their authentic Major Part
                      final grouped = <BookPart, List<BookChapter>>{};
                      for (final ch in filtered) {
                        final part = BookCatalog.partForChapterId(ch.id);
                        grouped.putIfAbsent(part, () => []).add(ch);
                      }
                      final partEntries = grouped.entries.toList();
                      final bottomInset =
                          MediaQuery.viewPaddingOf(context).bottom;

                      return Scrollbar(
                        child: ListView(
                          padding: EdgeInsets.fromLTRB(
                            16,
                            4,
                            16,
                            bottomInset + 96,
                          ),
                          children: [
                            // Pinned Continue Reading row
                            if (_readFilter == _HomeReadFilter.all &&
                                _selectedScope == null) ...[
                              AgySectionLabel(
                                hasResume ? s.continueReading : s.bookSection,
                                trailing:
                                    '${ArabicTextUtils.formatNumber(progress.completedChapters.length, useArabicIndic: useAr)} / ${ArabicTextUtils.formatNumber(chapters.length, useArabicIndic: useAr)}',
                              ),
                              _ChapterListRow(
                                title: hasResume
                                    ? s.chapterTitle(chapters[lastIdx])
                                    : s.appTitle,
                                isArabicTitle: s.isAr,
                                meta: hasResume
                                    ? s.formatPercent(
                                        (progress.lastChapterFraction * 100)
                                            .round(),
                                        useArabicIndic: useAr,
                                      )
                                    : s.start,
                                dotColor: p.dotOrange,
                                isSelected:
                                    widget.activeChapterIndex == lastIdx,
                                onTap: () => widget.onOpenChapter(
                                  hasResume ? lastIdx : 0,
                                ),
                              ),
                            ],

                            if (_readFilter != _HomeReadFilter.all) ...[
                              AgySectionLabel(
                                _filterLabel(s, _readFilter),
                                trailing: s.clear,
                                onTrailingTap: () => setState(
                                  () => _readFilter = _HomeReadFilter.all,
                                ),
                              ),
                            ],

                            // Clean folder-grouped chapters
                            for (final entry in partEntries) ...[
                              _PartGroupHeader(
                                title: s.partTitle(entry.key),
                                collapsed:
                                    _collapsedParts.contains(entry.key.number),
                                countLabel: ArabicTextUtils.formatNumber(
                                  entry.value.length,
                                  useArabicIndic: useAr,
                                ),
                                onTap: () {
                                  setState(() {
                                    if (_collapsedParts
                                        .contains(entry.key.number)) {
                                      _collapsedParts.remove(entry.key.number);
                                    } else {
                                      _collapsedParts.add(entry.key.number);
                                    }
                                  });
                                },
                              ),
                              if (!_collapsedParts.contains(entry.key.number))
                                for (final ch in entry.value)
                                  _ChapterListRow(
                                    title: s.chapterTitle(ch),
                                    isArabicTitle: s.isAr,
                                    meta: ArabicTextUtils.formatNumber(
                                      ch.id,
                                      useArabicIndic: useAr,
                                    ),
                                    dotColor: bookmarkedSet.contains(ch.index)
                                        ? p.dotOrange
                                        : progress.completedChapters
                                                .contains(ch.index)
                                            ? p.dotGreen
                                            : (ch.index == lastIdx && hasResume)
                                                ? p.inkMuted
                                                : null,
                                    isMuted: progress.completedChapters
                                        .contains(ch.index),
                                    isSelected:
                                        widget.activeChapterIndex == ch.index,
                                    onTap: () => widget.onOpenChapter(
                                      ch.index,
                                      matnOnly: _selectedScope == -4,
                                    ),
                                  ),
                            ],
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),

            // Signature Floating Bottom Pill Bar
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                padding: EdgeInsets.fromLTRB(
                  16,
                  18,
                  16,
                  MediaQuery.viewPaddingOf(context).bottom + 14,
                ),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      p.canvas.withValues(alpha: 0),
                      p.canvas.withValues(alpha: 0.92),
                      p.canvas,
                    ],
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Material(
                        color: p.surfaceElevated,
                        borderRadius: BorderRadius.circular(999),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(999),
                          onTap: widget.onOpenSearch,
                          child: Container(
                            height: 48,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(color: p.border, width: 1),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.search_rounded,
                                  size: 19,
                                  color: p.inkMuted,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    s.searchHint,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontFamily: AppTypography.uiFont,
                                      fontSize: 14,
                                      color: p.inkMuted,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    AgyCircleButton(
                      icon: Icons.bookmark_outline_rounded,
                      tooltip: s.libraryAndBookmarks,
                      size: 48,
                      badgeCount:
                          bookmarks.isNotEmpty ? bookmarks.length : null,
                      onPressed: () => widget.onOpenLibraryTab(0),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _filterLabel(AppStrings s, _HomeReadFilter filter) {
    switch (filter) {
      case _HomeReadFilter.all:
        return s.filterAll;
      case _HomeReadFilter.unread:
        return s.filterUnread;
      case _HomeReadFilter.completed:
        return s.filterCompleted;
      case _HomeReadFilter.bookmarked:
        return s.filterBookmarked;
    }
  }

  void _showFilterMenu(AppStrings s) {
    final p = context.palette;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: p.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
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
              Text(
                s.filterChaptersTitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: AppTypography.uiFont,
                  fontSize: 15.5,
                  fontWeight: FontWeight.w600,
                  color: p.ink,
                ),
              ),
              const SizedBox(height: 14),
              AgyGroupedCard(
                color: p.surfaceElevated,
                children: _HomeReadFilter.values.map((filter) {
                  final selected = _readFilter == filter;
                  return ListTile(
                    dense: true,
                    title: Text(
                      _filterLabel(s, filter),
                      style: TextStyle(
                        fontFamily: AppTypography.uiFont,
                        fontSize: 14.5,
                        fontWeight:
                            selected ? FontWeight.w600 : FontWeight.w400,
                        color: p.ink,
                      ),
                    ),
                    trailing: selected
                        ? Icon(Icons.check_rounded, size: 19, color: p.accent)
                        : null,
                    onTap: () {
                      setState(() => _readFilter = filter);
                      Navigator.of(ctx).pop();
                    },
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CapsuleIconButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final bool active;
  final VoidCallback onPressed;

  const _CapsuleIconButton({
    required this.icon,
    required this.tooltip,
    this.active = false,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      constraints: const BoxConstraints(minWidth: 40, minHeight: 36),
      padding: EdgeInsets.zero,
      icon: Icon(
        icon,
        size: 19,
        color: active ? p.accent : p.ink,
      ),
    );
  }
}

class _PartGroupHeader extends StatelessWidget {
  final String title;
  final bool collapsed;
  final String countLabel;
  final VoidCallback onTap;

  const _PartGroupHeader({
    required this.title,
    required this.collapsed,
    required this.countLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(4, 18, 4, 6),
        child: Row(
          children: [
            Icon(Icons.folder_outlined, size: 15, color: p.inkSubtle),
            const SizedBox(width: 7),
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: AppTypography.uiFont,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                  color: p.inkMuted,
                ),
              ),
            ),
            Text(
              countLabel,
              style: TextStyle(
                fontFamily: AppTypography.uiFont,
                fontSize: 11.5,
                color: p.inkSubtle,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(width: 4),
            AnimatedRotation(
              turns: collapsed ? (isRtl ? 0.25 : -0.25) : 0,
              duration: const Duration(milliseconds: 160),
              child: Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 16,
                color: p.inkSubtle,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Pure flat typographic row inspired directly by `dashboard.jpg` and `devices.jpg`.
class _ChapterListRow extends StatelessWidget {
  final String title;
  final bool isArabicTitle;
  final String meta;
  final Color? dotColor;
  final bool isMuted;
  final bool isSelected;
  final VoidCallback onTap;

  const _ChapterListRow({
    required this.title,
    this.isArabicTitle = true,
    required this.meta,
    this.dotColor,
    this.isMuted = false,
    this.isSelected = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final uiIsLtr = Directionality.of(context) == TextDirection.ltr;
    return Material(
      color: isSelected ? p.surfaceElevated : Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 13),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textDirection:
                      isArabicTitle ? TextDirection.rtl : TextDirection.ltr,
                  textAlign: uiIsLtr ? TextAlign.left : TextAlign.right,
                  style: TextStyle(
                    fontFamily: AppTypography.uiFont,
                    fontSize: 14.5,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                    color: isMuted ? p.inkMuted : p.ink,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                meta,
                style: TextStyle(
                  fontFamily: AppTypography.uiFont,
                  fontSize: 12,
                  color: p.inkSubtle,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                width: 8,
                child: dotColor != null
                    ? AgyStatusDot(color: dotColor!, size: 6)
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
