import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design/app_colors.dart';
import '../../core/design/app_typography.dart';
import '../../core/utils/arabic_text_utils.dart';
import '../../core/widgets/agy_primitives.dart';
import '../../data/book_catalog.dart';
import '../../state/providers.dart';

/// Filter view selected from the top Home pill switcher (`كل الأبواب ⌄`).
/// Values:
/// - `null` => All 10 parts (all 90 chapters)
/// - `1..10` => Specific major part
/// - `-1` => Bookmarks view shortcut
/// - `-2` => Highlights & Notes view shortcut
/// - `-3` => Progress & History view shortcut
/// - `-4` => Matn chapters only
Future<void> showAgyPartsSwitcherSheet({
  required BuildContext context,
  required int? selectedScope,
  required ValueChanged<int?> onSelectScope,
  required VoidCallback onOpenLibraryBookmarks,
  required VoidCallback onOpenLibraryHighlights,
  required VoidCallback onOpenLibraryProgress,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: context.palette.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.78,
      minChildSize: 0.5,
      maxChildSize: 0.94,
      builder: (_, scrollController) => _PartsSwitcherSheetBody(
        scrollController: scrollController,
        selectedScope: selectedScope,
        onSelectScope: (val) {
          Navigator.of(ctx).pop();
          onSelectScope(val);
        },
        onOpenLibraryBookmarks: () {
          Navigator.of(ctx).pop();
          onOpenLibraryBookmarks();
        },
        onOpenLibraryHighlights: () {
          Navigator.of(ctx).pop();
          onOpenLibraryHighlights();
        },
        onOpenLibraryProgress: () {
          Navigator.of(ctx).pop();
          onOpenLibraryProgress();
        },
      ),
    ),
  );
}

class _PartsSwitcherSheetBody extends ConsumerStatefulWidget {
  final ScrollController scrollController;
  final int? selectedScope;
  final ValueChanged<int?> onSelectScope;
  final VoidCallback onOpenLibraryBookmarks;
  final VoidCallback onOpenLibraryHighlights;
  final VoidCallback onOpenLibraryProgress;

  const _PartsSwitcherSheetBody({
    required this.scrollController,
    required this.selectedScope,
    required this.onSelectScope,
    required this.onOpenLibraryBookmarks,
    required this.onOpenLibraryHighlights,
    required this.onOpenLibraryProgress,
  });

  @override
  ConsumerState<_PartsSwitcherSheetBody> createState() =>
      _PartsSwitcherSheetBodyState();
}

class _PartsSwitcherSheetBodyState
    extends ConsumerState<_PartsSwitcherSheetBody> {
  final TextEditingController _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final progress = ref.watch(readingProgressProvider);
    final bookmarks = ref.watch(bookmarksProvider);
    final highlights = ref.watch(highlightsProvider);
    final useAr = ref.watch(readerSettingsProvider).useArabicNumerals;
    final chapters = ref.watch(chaptersProvider).valueOrNull ?? const [];

    final normQ = ArabicTextUtils.normalizeForSearch(_query.trim());
    final visibleParts = BookCatalog.parts.where((part) {
      if (normQ.isEmpty) return true;
      return ArabicTextUtils.normalizeForSearch(part.title).contains(normQ) ||
          ArabicTextUtils.normalizeForSearch(part.subtitle).contains(normQ);
    }).toList();

    return Column(
      children: [
        const SizedBox(height: 10),
        Container(
          width: 36,
          height: 4,
          decoration: BoxDecoration(
            color: p.inkSubtle.withValues(alpha: 0.45),
            borderRadius: BorderRadius.circular(999),
          ),
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              AgyCircleButton(
                icon: Icons.close_rounded,
                tooltip: 'إغلاق',
                size: 34,
                backgroundColor: p.surfaceElevated,
                onPressed: () => Navigator.of(context).pop(),
              ),
              Expanded(
                child: Text(
                  'الأبواب والمكتبة',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: AppTypography.uiFont,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: p.ink,
                  ),
                ),
              ),
              const SizedBox(width: 34),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: TextField(
            controller: _search,
            onChanged: (v) => setState(() => _query = v),
            style: TextStyle(
              fontFamily: AppTypography.uiFont,
              fontSize: 14,
              color: p.ink,
            ),
            decoration: InputDecoration(
              hintText: 'تصفية الأبواب...',
              prefixIcon: Icon(Icons.search_rounded, size: 19, color: p.inkMuted),
              fillColor: p.surfaceElevated,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Expanded(
          child: ListView(
            controller: widget.scrollController,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
            children: [
              if (normQ.isEmpty) ...[
                AgyGroupedCard(
                  color: p.surfaceElevated,
                  children: [
                    _SheetRow(
                      icon: Icons.menu_book_outlined,
                      title: 'كل الأبواب',
                      subtitle: ArabicTextUtils.formatChaptersCount(
                        90,
                        useArabicIndic: useAr,
                      ),
                      selected: widget.selectedScope == null,
                      onTap: () => widget.onSelectScope(null),
                    ),
                    _SheetRow(
                      icon: Icons.subject_rounded,
                      title: 'الفصول ذات المتن المستقل',
                      subtitle: 'للمراجعة السريعة لقواعد قطر الندى',
                      selected: widget.selectedScope == -4,
                      onTap: () => widget.onSelectScope(-4),
                    ),
                  ],
                ),
                const AgySectionLabel('مكتبتي'),
                AgyGroupedCard(
                  color: p.surfaceElevated,
                  children: [
                    _SheetRow(
                      icon: Icons.bookmark_outline_rounded,
                      title: 'العلامات المرجعية',
                      subtitle:
                          '${ArabicTextUtils.formatNumber(bookmarks.length, useArabicIndic: useAr)} محفوظ',
                      dotColor: bookmarks.isNotEmpty ? p.dotOrange : null,
                      selected: false,
                      showChevron: true,
                      onTap: widget.onOpenLibraryBookmarks,
                    ),
                    _SheetRow(
                      icon: Icons.border_color_outlined,
                      title: 'التظليلات والحواشي',
                      subtitle:
                          '${ArabicTextUtils.formatNumber(highlights.length, useArabicIndic: useAr)} ملاحظة',
                      dotColor: highlights.isNotEmpty ? p.dotBlue : null,
                      selected: false,
                      showChevron: true,
                      onTap: widget.onOpenLibraryHighlights,
                    ),
                    _SheetRow(
                      icon: Icons.insights_outlined,
                      title: 'التقدّم وسجل القراءة',
                      subtitle:
                          'أُنجز ${ArabicTextUtils.formatNumber(progress.completedChapters.length, useArabicIndic: useAr)} من ${ArabicTextUtils.formatNumber(90, useArabicIndic: useAr)}',
                      selected: false,
                      showChevron: true,
                      onTap: widget.onOpenLibraryProgress,
                    ),
                  ],
                ),
              ],
              const AgySectionLabel('أبواب الكتاب'),
              AgyGroupedCard(
                color: p.surfaceElevated,
                children: visibleParts.map((part) {
                  final partChapters = chapters
                      .where((c) => c.meta.partNumber == part.number)
                      .toList();
                  final done = partChapters
                      .where(
                          (c) => progress.completedChapters.contains(c.index))
                      .length;
                  final allDone =
                      partChapters.isNotEmpty && done == partChapters.length;

                  return _SheetRow(
                    icon: Icons.folder_outlined,
                    title: part.title,
                    subtitle:
                        '${ArabicTextUtils.formatChaptersCount(part.chapterCount, useArabicIndic: useAr)} · أُنجز ${ArabicTextUtils.formatNumber(done, useArabicIndic: useAr)}',
                    dotColor: allDone ? p.dotGreen : (done > 0 ? p.dotBlue : null),
                    selected: widget.selectedScope == part.number,
                    onTap: () => widget.onSelectScope(part.number),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SheetRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color? dotColor;
  final bool selected;
  final bool showChevron;
  final VoidCallback onTap;

  const _SheetRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.dotColor,
    required this.selected,
    this.showChevron = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Material(
      color: selected ? p.accentSoft.withValues(alpha: 0.45) : Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Icon(
                icon,
                size: 19,
                color: selected ? p.accent : p.inkMuted,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: AppTypography.uiFont,
                        fontSize: 14.5,
                        fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                        color: p.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        if (dotColor != null) ...[
                          AgyStatusDot(color: dotColor!, size: 6),
                          const SizedBox(width: 6),
                        ],
                        Expanded(
                          child: Text(
                            subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: AppTypography.uiFont,
                              fontSize: 12,
                              color: p.inkMuted,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (selected)
                Icon(Icons.check_rounded, size: 19, color: p.accent)
              else if (showChevron)
                Icon(Icons.chevron_right_rounded, size: 18, color: p.inkSubtle),
            ],
          ),
        ),
      ),
    );
  }
}
