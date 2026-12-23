import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design/app_colors.dart';
import '../../core/design/app_spacing.dart';
import '../../core/design/app_typography.dart';
import '../../core/utils/arabic_text_utils.dart';
import '../../core/widgets/app_empty_state.dart';
import '../../core/widgets/arabic_card.dart';
import '../../core/widgets/islamic_ornaments.dart';
import '../../data/book_catalog.dart';
import '../../data/models/book_models.dart';
import '../../state/providers.dart';

/// Unified personal Library: Bookmarks, Highlights & Notes, and Reading Progress/History.
class LibraryScreen extends ConsumerStatefulWidget {
  final void Function(int chapterIndex, {String? highlightQuery}) onOpenChapter;

  const LibraryScreen({
    super.key,
    required this.onOpenChapter,
  });

  @override
  ConsumerState<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends ConsumerState<LibraryScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  String? _highlightColorFilter; // null = all

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final chaptersAsync = ref.watch(chaptersProvider);
    final settings = ref.watch(readerSettingsProvider);

    return PaperTextureBackground(
      enabled: settings.showPaperTexture,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppSpacing.maxShellContentWidth,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.md,
                  AppSpacing.md,
                  AppSpacing.xs,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'مكتبتي',
                      style: TextStyle(
                        fontFamily: AppTypography.uiFont,
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: p.ink,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'علاماتك المرجعية وحواشيك وتقدّمك محفوظة محلياً على جهازك',
                      style: TextStyle(
                        fontFamily: AppTypography.uiFont,
                        fontSize: 12.5,
                        color: p.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: p.surfaceSunken,
                    borderRadius: BorderRadius.circular(13),
                    border: Border.all(color: p.hairline),
                  ),
                  child: TabBar(
                    controller: _tabController,
                    indicatorSize: TabBarIndicatorSize.tab,
                    dividerColor: Colors.transparent,
                    indicator: BoxDecoration(
                      color: p.surfaceElevated,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: p.hairline),
                    ),
                    labelColor: p.dewInk,
                    unselectedLabelColor: p.inkMuted,
                    labelStyle: const TextStyle(
                      fontFamily: AppTypography.uiFont,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                    unselectedLabelStyle: const TextStyle(
                      fontFamily: AppTypography.uiFont,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                    tabs: const [
                      Tab(text: 'العلامات'),
                      Tab(text: 'الحواشي'),
                      Tab(text: 'التقدّم'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: chaptersAsync.when(
                  loading: () => const AppLoadingState(),
                  error: (_, __) => AppEmptyState(
                    icon: Icons.error_outline_rounded,
                    title: 'تعذّر تحميل المكتبة',
                    message: 'يرجى إعادة المحاولة.',
                    actionLabel: 'إعادة المحاولة',
                    onAction: () => ref.invalidate(chaptersProvider),
                  ),
                  data: (chapters) => TabBarView(
                    controller: _tabController,
                    children: [
                      _buildBookmarksTab(chapters, settings.useArabicNumerals),
                      _buildHighlightsTab(chapters, settings.useArabicNumerals),
                      _buildProgressTab(chapters, settings.useArabicNumerals),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBookmarksTab(List<BookChapter> chapters, bool useAr) {
    final p = context.palette;
    final bookmarks = ref.watch(bookmarksProvider);

    if (bookmarks.isEmpty) {
      return const AppEmptyState(
        icon: Icons.bookmark_outline_rounded,
        title: 'لا توجد علامات مرجعية بعد',
        message:
            'أثناء القراءة اضغط على أيقونة العلامة في الشريط العلوي لحفظ الفصول التي تودّ الرجوع إليها.',
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.xs,
        AppSpacing.md,
        AppSpacing.xxxl,
      ),
      itemCount: bookmarks.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, idx) {
        final bm = bookmarks[idx];
        if (bm.chapterIndex < 0 || bm.chapterIndex >= chapters.length) {
          return const SizedBox.shrink();
        }
        final ch = chapters[bm.chapterIndex];
        final part = BookCatalog.partForChapterId(ch.id);

        return ArabicCard(
          onTap: () => widget.onOpenChapter(ch.index),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ChapterIndexBadge(
                label: ArabicTextUtils.formatNumber(ch.id, useArabicIndic: useAr),
                isActive: true,
                size: 36,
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
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: p.matnRubric,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      ch.title,
                      style: TextStyle(
                        fontFamily: AppTypography.classicReadingFont,
                        fontSize: 17.5,
                        fontWeight: FontWeight.w700,
                        color: p.ink,
                      ),
                    ),
                    if (bm.snippet.isNotEmpty) ...[
                      const SizedBox(height: 5),
                      Text(
                        bm.snippet,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: AppTypography.classicReadingFont,
                          fontSize: 14.5,
                          color: p.inkMuted,
                          height: 1.55,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              IconButton(
                tooltip: 'إزالة العلامة',
                onPressed: () =>
                    ref.read(bookmarksProvider.notifier).removeAt(ch.index),
                icon: Icon(
                  Icons.bookmark_remove_outlined,
                  color: p.inkSubtle,
                  size: 20,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHighlightsTab(List<BookChapter> chapters, bool useAr) {
    final p = context.palette;
    final all = ref.watch(highlightsProvider);
    final filtered = _highlightColorFilter == null
        ? all
        : all.where((h) => h.colorToken == _highlightColorFilter).toList();

    return Column(
      children: [
        if (all.isNotEmpty)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: 6,
            ),
            child: Row(
              children: [
                _colorFilterChip(p, null, 'الكل'),
                const SizedBox(width: 8),
                _colorFilterChip(p, 'amber', 'عنبري'),
                const SizedBox(width: 8),
                _colorFilterChip(p, 'sage', 'زمردي'),
                const SizedBox(width: 8),
                _colorFilterChip(p, 'rose', 'عقيقي'),
              ],
            ),
          ),
        Expanded(
          child: filtered.isEmpty
              ? AppEmptyState(
                  icon: Icons.border_color_outlined,
                  title: all.isEmpty
                      ? 'لا توجد تظليلات أو حواشٍ بعد'
                      : 'لا توجد نتائج لهذا اللون',
                  message: all.isEmpty
                      ? 'اضغط مطوّلاً على أي فقرة أثناء القراءة (أو اضغط زر «تظليل / حاشية») لحفظ فوائدك النحوية.'
                      : 'اختر «الكل» لعرض جميع التظليلات والحواشي.',
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.xs,
                    AppSpacing.md,
                    AppSpacing.xxxl,
                  ),
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, idx) {
                    final h = filtered[idx];
                    if (h.chapterIndex < 0 ||
                        h.chapterIndex >= chapters.length) {
                      return const SizedBox.shrink();
                    }
                    final ch = chapters[h.chapterIndex];
                    final swatch = p.highlightSwatchFor(h.colorToken);

                    return ArabicCard(
                      padding: const EdgeInsets.all(14),
                      onTap: () => widget.onOpenChapter(ch.index),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 10,
                                height: 10,
                                decoration: BoxDecoration(
                                  color: swatch,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 7),
                              Expanded(
                                child: Text(
                                  ch.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontFamily: AppTypography.uiFont,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    color: p.dewInk,
                                  ),
                                ),
                              ),
                              IconButton(
                                tooltip: 'نسخ مع الإحالة',
                                visualDensity: VisualDensity.compact,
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
                                    const SnackBar(
                                      content: Text('تم نسخ النص مع الإحالة'),
                                    ),
                                  );
                                },
                                icon: Icon(Icons.copy_rounded,
                                    size: 17, color: p.inkMuted),
                              ),
                              IconButton(
                                tooltip: 'حذف',
                                visualDensity: VisualDensity.compact,
                                onPressed: () => ref
                                    .read(highlightsProvider.notifier)
                                    .deleteById(h.id),
                                icon: Icon(Icons.delete_outline_rounded,
                                    size: 18, color: p.inkSubtle),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: p.highlightColorFor(h.colorToken),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              h.text,
                              maxLines: 4,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: AppTypography.classicReadingFont,
                                fontSize: 15.5,
                                color: p.ink,
                                height: 1.7,
                              ),
                            ),
                          ),
                          if (h.note != null && h.note!.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(Icons.edit_note_rounded,
                                    size: 17, color: swatch),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    h.note!,
                                    style: TextStyle(
                                      fontFamily: AppTypography.uiFont,
                                      fontSize: 13,
                                      color: p.inkMuted,
                                      height: 1.5,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _colorFilterChip(QatrPalette p, String? token, String label) {
    final selected = _highlightColorFilter == token;
    final swatch = token != null ? p.highlightSwatchFor(token) : p.dewInk;
    return ChoiceChip(
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (token != null) ...[
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(color: swatch, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
          ],
          Text(label),
        ],
      ),
      selected: selected,
      showCheckmark: false,
      selectedColor: p.dewWash,
      backgroundColor: p.surface,
      side: BorderSide(color: selected ? p.dewInk : p.hairline),
      onSelected: (_) => setState(() => _highlightColorFilter = token),
    );
  }

  Widget _buildProgressTab(List<BookChapter> chapters, bool useAr) {
    final p = context.palette;
    final progress = ref.watch(readingProgressProvider);
    final history = ref.watch(readingHistoryProvider);
    final done = progress.completedChapters.length;
    final total = chapters.length;
    final fraction = total == 0 ? 0.0 : (done / total).clamp(0.0, 1.0);

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.xs,
        AppSpacing.md,
        AppSpacing.xxxl,
      ),
      children: [
        ArabicCard(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              SizedBox(
                width: 72,
                height: 72,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CircularProgressIndicator(
                      value: fraction,
                      strokeWidth: 5.5,
                      backgroundColor: p.hairline,
                      color: p.dewInk,
                    ),
                    Text(
                      '${ArabicTextUtils.formatNumber((fraction * 100).round(), useArabicIndic: useAr)}٪',
                      style: TextStyle(
                        fontFamily: AppTypography.uiFont,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: p.dewInk,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'تقدّم قراءة الكتاب',
                      style: TextStyle(
                        fontFamily: AppTypography.uiFont,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: p.ink,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'أنجزتَ ${ArabicTextUtils.formatNumber(done, useArabicIndic: useAr)} من أصل ${ArabicTextUtils.formatNumber(total, useArabicIndic: useAr)} فصلاً',
                      style: TextStyle(
                        fontFamily: AppTypography.uiFont,
                        fontSize: 13,
                        color: p.inkMuted,
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (done > 0 || history.isNotEmpty)
                      TextButton(
                        onPressed: () => _confirmReset(context),
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: Text(
                          'إعادة ضبط التقدّم والسجل',
                          style: TextStyle(
                            fontSize: 12,
                            color: p.matnRubric,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'التقدّم حسب الأبواب الكبرى',
          style: TextStyle(
            fontFamily: AppTypography.uiFont,
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: p.ink,
          ),
        ),
        const SizedBox(height: 10),
        ArabicCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Column(
            children: BookCatalog.parts.map((part) {
              final partCh = chapters
                  .where((c) => c.meta.partNumber == part.number)
                  .toList();
              final partDone = partCh
                  .where((c) => progress.completedChapters.contains(c.index))
                  .length;
              final f = partCh.isEmpty ? 0.0 : partDone / partCh.length;
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            part.title,
                            style: TextStyle(
                              fontFamily: AppTypography.uiFont,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: p.ink,
                            ),
                          ),
                        ),
                        Text(
                          '${ArabicTextUtils.formatNumber(partDone, useArabicIndic: useAr)} / ${ArabicTextUtils.formatNumber(partCh.length, useArabicIndic: useAr)}',
                          style: TextStyle(
                            fontFamily: AppTypography.uiFont,
                            fontSize: 12,
                            color: p.inkSubtle,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: f,
                        minHeight: 4,
                        backgroundColor: p.hairline,
                        color: f >= 1.0 ? p.dewInk : p.brassAccent,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
        if (history.isNotEmpty) ...[
          const SizedBox(height: 22),
          Text(
            'سجل القراءة الأخير',
            style: TextStyle(
              fontFamily: AppTypography.uiFont,
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: p.ink,
            ),
          ),
          const SizedBox(height: 10),
          ...history.take(12).map((item) {
            if (item.chapterIndex < 0 || item.chapterIndex >= chapters.length) {
              return const SizedBox.shrink();
            }
            final ch = chapters[item.chapterIndex];
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: ArabicCard(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                onTap: () => widget.onOpenChapter(ch.index),
                child: Row(
                  children: [
                    ChapterIndexBadge(
                      label: ArabicTextUtils.formatNumber(
                        ch.id,
                        useArabicIndic: useAr,
                      ),
                      size: 32,
                      isRead: progress.completedChapters.contains(ch.index),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        ch.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: AppTypography.classicReadingFont,
                          fontSize: 16.5,
                          color: p.ink,
                        ),
                      ),
                    ),
                    Text(
                      '${ArabicTextUtils.formatNumber((item.progress * 100).round(), useArabicIndic: useAr)}٪',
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
            );
          }),
        ],
      ],
    );
  }

  void _confirmReset(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('إعادة ضبط التقدّم؟'),
        content: const Text(
          'سيتم مسح علامات إتمام الفصول وسجل القراءة فقط، وتبقى علاماتك المرجعية وحواشيك محفوظة.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () {
              ref.read(readingProgressProvider.notifier).resetProgress();
              ref.read(readingHistoryProvider.notifier).clear();
              Navigator.of(ctx).pop();
            },
            child: const Text('إعادة الضبط'),
          ),
        ],
      ),
    );
  }
}
