import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design/app_colors.dart';
import '../../core/design/app_spacing.dart';
import '../../core/design/app_typography.dart';
import '../../core/utils/arabic_text_utils.dart';
import '../../core/widgets/app_empty_state.dart';
import '../../core/widgets/islamic_ornaments.dart';
import '../../data/book_catalog.dart';
import '../../data/models/book_models.dart';
import '../../state/providers.dart';

/// Opens the authentic 10-part Table of Contents as a draggable modal sheet.
Future<void> showTableOfContentsSheet({
  required BuildContext context,
  required int currentChapterIndex,
  required ValueChanged<int> onSelectChapter,
  int? initialExpandedPart,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: context.palette.surfaceElevated,
    shape: const RoundedRectangleBorder(
      borderRadius: AppSpacing.sheetTopRadius,
    ),
    builder: (ctx) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.78,
      minChildSize: 0.45,
      maxChildSize: 0.94,
      builder: (_, scrollController) => TableOfContentsView(
        scrollController: scrollController,
        currentChapterIndex: currentChapterIndex,
        initialExpandedPart: initialExpandedPart,
        isModal: true,
        onSelectChapter: (idx) {
          Navigator.of(ctx).pop();
          onSelectChapter(idx);
        },
      ),
    ),
  );
}

/// Full-featured Table of Contents grouped by the 10 authentic Major Parts.
class TableOfContentsView extends ConsumerStatefulWidget {
  final ScrollController? scrollController;
  final int currentChapterIndex;
  final int? initialExpandedPart;
  final bool isModal;
  final ValueChanged<int> onSelectChapter;

  const TableOfContentsView({
    super.key,
    this.scrollController,
    required this.currentChapterIndex,
    this.initialExpandedPart,
    this.isModal = false,
    required this.onSelectChapter,
  });

  @override
  ConsumerState<TableOfContentsView> createState() =>
      _TableOfContentsViewState();
}

class _TableOfContentsViewState extends ConsumerState<TableOfContentsView> {
  final TextEditingController _filterController = TextEditingController();
  late final Set<int> _expandedParts;
  String _query = '';

  @override
  void initState() {
    super.initState();
    final activePart = widget.initialExpandedPart ??
        BookCatalog.partForChapterId(widget.currentChapterIndex + 1).number;
    _expandedParts = {activePart};
  }

  @override
  void dispose() {
    _filterController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final chaptersAsync = ref.watch(chaptersProvider);
    final progress = ref.watch(readingProgressProvider);
    final bookmarks = ref.watch(bookmarksProvider);
    final useArDigits = ref.watch(readerSettingsProvider).useArabicNumerals;
    final bookmarkedSet = bookmarks.map((b) => b.chapterIndex).toSet();

    return Column(
      children: [
        if (widget.isModal) ...[
          const SizedBox(height: 10),
          Container(
            width: 42,
            height: 4.5,
            decoration: BoxDecoration(
              color: p.hairline,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
          const SizedBox(height: 14),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: Row(
              children: [
                GeometricRosette(size: 16, color: p.brassAccent),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'فهرس الكتاب الكامل',
                    style: TextStyle(
                      fontFamily: AppTypography.uiFont,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: p.ink,
                    ),
                  ),
                ),
                Text(
                  '${ArabicTextUtils.formatNumber(progress.completedChapters.length, useArabicIndic: useArDigits)} / ${ArabicTextUtils.formatNumber(90, useArabicIndic: useArDigits)}',
                  style: TextStyle(
                    fontFamily: AppTypography.uiFont,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: p.dewInk,
                  ),
                ),
                const SizedBox(width: 4),
                IconButton(
                  tooltip: 'إغلاق',
                  onPressed: () => Navigator.of(context).pop(),
                  icon: Icon(Icons.close_rounded, color: p.inkMuted, size: 22),
                ),
              ],
            ),
          ),
        ],
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.xs,
            AppSpacing.md,
            AppSpacing.sm,
          ),
          child: TextField(
            controller: _filterController,
            textInputAction: TextInputAction.search,
            onChanged: (val) => setState(() => _query = val.trim()),
            decoration: InputDecoration(
              hintText: 'تصفية الأبواب والفصول...',
              prefixIcon: Icon(Icons.search_rounded, color: p.inkSubtle),
              suffixIcon: _query.isNotEmpty
                  ? IconButton(
                      tooltip: 'مسح',
                      icon: Icon(Icons.clear_rounded, color: p.inkSubtle),
                      onPressed: () {
                        _filterController.clear();
                        setState(() => _query = '');
                      },
                    )
                  : null,
              fillColor: p.canvas,
            ),
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: chaptersAsync.when(
            loading: () => const AppLoadingState(),
            error: (err, _) => AppEmptyState(
              icon: Icons.error_outline_rounded,
              title: 'تعذّر تحميل الفهرس',
              message: 'حدث خطأ أثناء قراءة أبواب الكتاب.',
              actionLabel: 'إعادة المحاولة',
              onAction: () => ref.invalidate(chaptersProvider),
            ),
            data: (chapters) {
              final normQuery = ArabicTextUtils.normalizeForSearch(_query);
              final filteredParts = <BookPart, List<BookChapter>>{};

              for (final part in BookCatalog.parts) {
                final partChapters = chapters.where((c) {
                  if (c.meta.partNumber != part.number) return false;
                  if (normQuery.isEmpty) return true;
                  final partMatch =
                      ArabicTextUtils.normalizeForSearch(part.title)
                          .contains(normQuery);
                  return partMatch || c.normalizedTitle.contains(normQuery);
                }).toList();
                if (partChapters.isNotEmpty) {
                  filteredParts[part] = partChapters;
                }
              }

              if (filteredParts.isEmpty) {
                return const AppEmptyState(
                  icon: Icons.filter_list_off_rounded,
                  title: 'لا توجد فصول مطابقة',
                  message: 'جرّب البحث باسم باب آخر مثل «المنادى» أو «النعت».',
                );
              }

              final entries = filteredParts.entries.toList();
              return ListView.separated(
                controller: widget.scrollController,
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.sm,
                  AppSpacing.md,
                  AppSpacing.xxl,
                ),
                itemCount: entries.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, idx) {
                  final part = entries[idx].key;
                  final partChapters = entries[idx].value;
                  final isExpanded =
                      normQuery.isNotEmpty || _expandedParts.contains(part.number);
                  final completedInPart = partChapters
                      .where((c) => progress.completedChapters.contains(c.index))
                      .length;

                  return Container(
                    decoration: BoxDecoration(
                      color: p.surface,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                      border: Border.all(
                        color: isExpanded
                            ? p.dewInk.withValues(alpha: 0.35)
                            : p.hairline,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        InkWell(
                          onTap: () {
                            setState(() {
                              if (_expandedParts.contains(part.number)) {
                                _expandedParts.remove(part.number);
                              } else {
                                _expandedParts.add(part.number);
                              }
                            });
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 13,
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 34,
                                  height: 34,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: p.brassWash,
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: p.brassAccent.withValues(alpha: 0.4),
                                    ),
                                  ),
                                  child: Text(
                                    ArabicTextUtils.formatNumber(
                                      part.number,
                                      useArabicIndic: useArDigits,
                                    ),
                                    style: TextStyle(
                                      fontFamily: AppTypography.uiFont,
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                      color: p.ink,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        part.title,
                                        style: TextStyle(
                                          fontFamily: AppTypography.uiFont,
                                          fontSize: 14.5,
                                          fontWeight: FontWeight.w700,
                                          color: p.ink,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${ArabicTextUtils.formatChaptersCount(partChapters.length, useArabicIndic: useArDigits)} · ${ArabicTextUtils.formatNumber(completedInPart, useArabicIndic: useArDigits)} مقروء',
                                        style: TextStyle(
                                          fontFamily: AppTypography.uiFont,
                                          fontSize: 12,
                                          color: p.inkSubtle,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                AnimatedRotation(
                                  turns: isExpanded ? 0.5 : 0,
                                  duration: const Duration(milliseconds: 220),
                                  child: Icon(
                                    Icons.keyboard_arrow_down_rounded,
                                    color: p.inkMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        AnimatedCrossFade(
                          duration: const Duration(milliseconds: 220),
                          crossFadeState: isExpanded
                              ? CrossFadeState.showSecond
                              : CrossFadeState.showFirst,
                          firstChild: const SizedBox.shrink(),
                          secondChild: Column(
                            children: [
                              Divider(height: 1, color: p.hairline),
                              for (int i = 0; i < partChapters.length; i++) ...[
                                _ChapterRow(
                                  chapter: partChapters[i],
                                  isActive: partChapters[i].index ==
                                      widget.currentChapterIndex,
                                  isRead: progress.completedChapters
                                      .contains(partChapters[i].index),
                                  isBookmarked: bookmarkedSet
                                      .contains(partChapters[i].index),
                                  useArabicDigits: useArDigits,
                                  onTap: () => widget
                                      .onSelectChapter(partChapters[i].index),
                                ),
                                if (i < partChapters.length - 1)
                                  Divider(
                                    height: 1,
                                    indent: 60,
                                    color: p.hairline.withValues(alpha: 0.6),
                                  ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

class _ChapterRow extends StatelessWidget {
  final BookChapter chapter;
  final bool isActive;
  final bool isRead;
  final bool isBookmarked;
  final bool useArabicDigits;
  final VoidCallback onTap;

  const _ChapterRow({
    required this.chapter,
    required this.isActive,
    required this.isRead,
    required this.isBookmarked,
    required this.useArabicDigits,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Material(
      color: isActive ? p.dewWash.withValues(alpha: 0.72) : Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          child: Row(
            children: [
              ChapterIndexBadge(
                label: ArabicTextUtils.formatNumber(
                  chapter.id,
                  useArabicIndic: useArabicDigits,
                ),
                isActive: isActive,
                isRead: isRead,
                size: 34,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      chapter.title,
                      style: TextStyle(
                        fontFamily: AppTypography.classicReadingFont,
                        fontSize: 16.5,
                        fontWeight: isActive ? FontWeight.w700 : FontWeight.w400,
                        color: isActive ? p.dewInk : p.ink,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        if (chapter.meta.hasMatnBlock) ...[
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 1.5,
                            ),
                            decoration: BoxDecoration(
                              color: p.matnWash,
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: Text(
                              'متن وشرح',
                              style: TextStyle(
                                fontFamily: AppTypography.uiFont,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                                color: p.matnRubric,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                        ],
                        Text(
                          ArabicTextUtils.formatReadingTime(
                            chapter.wordCount,
                            useArabicIndic: useArabicDigits,
                          ),
                          style: TextStyle(
                            fontFamily: AppTypography.uiFont,
                            fontSize: 11.5,
                            color: p.inkSubtle,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (isBookmarked)
                Padding(
                  padding: const EdgeInsets.only(left: 4),
                  child: Icon(
                    Icons.bookmark_rounded,
                    size: 18,
                    color: p.brassAccent,
                  ),
                ),
              if (isRead)
                Icon(
                  Icons.check_circle_rounded,
                  size: 17,
                  color: p.dewInk.withValues(alpha: 0.78),
                )
              else
                Icon(
                  Icons.chevron_right_rounded,
                  size: 20,
                  color: p.inkSubtle.withValues(alpha: 0.7),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
