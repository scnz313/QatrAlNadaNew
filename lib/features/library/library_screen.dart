import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design/app_colors.dart';
import '../../core/design/app_typography.dart';
import '../../core/utils/arabic_text_utils.dart';
import '../../core/widgets/agy_primitives.dart';
import '../../data/book_catalog.dart';
import '../../data/models/book_models.dart';
import '../../state/providers.dart';

/// Minimal Antigravity-style Library screen pushed from Home's bookmark circle or switcher sheet.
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
    final chaptersAsync = ref.watch(chaptersProvider);
    final useAr = ref.watch(readerSettingsProvider).useArabicNumerals;

    return Scaffold(
      backgroundColor: p.canvas,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
              child: Row(
                children: [
                  AgyCircleButton(
                    icon: Icons.arrow_back_rounded,
                    tooltip: 'رجوع',
                    size: 36,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'المكتبة',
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
                items: const [
                  (0, 'العلامات'),
                  (1, 'الحواشي'),
                  (2, 'التقدّم'),
                ],
                onChanged: (idx) => setState(() => _tabIndex = idx),
              ),
            ),
            Divider(height: 0.75, color: p.divider),
            Expanded(
              child: chaptersAsync.when(
                loading: () => const AgyLoadingState(),
                error: (_, __) => const AgyEmptyState(
                  icon: Icons.error_outline_rounded,
                  title: 'تعذّر التحميل',
                  message: 'يرجى إعادة المحاولة.',
                ),
                data: (chapters) {
                  if (_tabIndex == 0) return _bookmarksView(chapters, useAr);
                  if (_tabIndex == 1) return _highlightsView(chapters);
                  return _progressView(chapters, useAr);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bookmarksView(List<BookChapter> chapters, bool useAr) {
    final p = context.palette;
    final bookmarks = ref.watch(bookmarksProvider);
    if (bookmarks.isEmpty) {
      return const AgyEmptyState(
        icon: Icons.bookmark_outline_rounded,
        title: 'لا توجد علامات مرجعية',
        message: 'احفظ أي فصل من قائمة خيارات القارئ للوصول إليه بسرعة.',
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        AgyGroupedCard(
          color: p.surface,
          children: bookmarks.map((bm) {
            if (bm.chapterIndex < 0 || bm.chapterIndex >= chapters.length) {
              return const SizedBox.shrink();
            }
            final ch = chapters[bm.chapterIndex];
            return ListTile(
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              leading: AgyStatusDot(color: p.dotOrange, size: 7),
              title: Text(
                ch.title,
                style: TextStyle(
                  fontFamily: AppTypography.uiFont,
                  fontSize: 14.5,
                  fontWeight: FontWeight.w500,
                  color: p.ink,
                ),
              ),
              subtitle: Text(
                'الفصل ${ArabicTextUtils.formatNumber(ch.id, useArabicIndic: useAr)}',
                style: TextStyle(
                  fontFamily: AppTypography.uiFont,
                  fontSize: 12,
                  color: p.inkMuted,
                ),
              ),
              trailing: IconButton(
                tooltip: 'إزالة',
                onPressed: () =>
                    ref.read(bookmarksProvider.notifier).removeAt(ch.index),
                icon: Icon(Icons.close_rounded, size: 18, color: p.inkSubtle),
              ),
              onTap: () => widget.onOpenChapter(ch.index),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _highlightsView(List<BookChapter> chapters) {
    final p = context.palette;
    final items = ref.watch(highlightsProvider);
    if (items.isEmpty) {
      return const AgyEmptyState(
        icon: Icons.border_color_outlined,
        title: 'لا توجد حواشٍ أو تظليلات',
        message: 'اضغط مطوّلاً على أي فقرة أثناء القراءة لتظليلها أو تدوين ملاحظة.',
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        AgyGroupedCard(
          color: p.surface,
          children: items.map((h) {
            if (h.chapterIndex < 0 || h.chapterIndex >= chapters.length) {
              return const SizedBox.shrink();
            }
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
                          tooltip: 'نسخ مع الإحالة',
                          icon: Icon(Icons.copy_rounded,
                              size: 16, color: p.inkMuted),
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
                                  content: Text('تم نسخ النص مع الإحالة')),
                            );
                          },
                        ),
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          tooltip: 'حذف',
                          icon: Icon(Icons.delete_outline_rounded,
                              size: 17, color: p.inkSubtle),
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
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _progressView(List<BookChapter> chapters, bool useAr) {
    final p = context.palette;
    final progress = ref.watch(readingProgressProvider);
    final done = progress.completedChapters.length;
    final total = chapters.length;
    final pct = total == 0 ? 0.0 : (done / total).clamp(0.0, 1.0);

    return ListView(
      padding: const EdgeInsets.all(16),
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
                        '${ArabicTextUtils.formatNumber((pct * 100).round(), useArabicIndic: useAr)}٪',
                        style: TextStyle(
                          fontFamily: AppTypography.uiFont,
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: p.ink,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'أُنجز ${ArabicTextUtils.formatNumber(done, useArabicIndic: useAr)} من ${ArabicTextUtils.formatNumber(total, useArabicIndic: useAr)} فصلاً',
                          style: TextStyle(
                            fontFamily: AppTypography.uiFont,
                            fontSize: 13.5,
                            color: p.inkMuted,
                          ),
                        ),
                      ),
                      if (done > 0)
                        TextButton(
                          onPressed: () {
                            ref
                                .read(readingProgressProvider.notifier)
                                .resetProgress();
                            ref.read(readingHistoryProvider.notifier).clear();
                          },
                          child: const Text('تصفير'),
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
        const AgySectionLabel('الأبواب'),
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
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      part.title,
                      style: TextStyle(
                        fontFamily: AppTypography.uiFont,
                        fontSize: 13.5,
                        color: p.ink,
                      ),
                    ),
                  ),
                  Text(
                    '${ArabicTextUtils.formatNumber(partDone, useArabicIndic: useAr)} / ${ArabicTextUtils.formatNumber(partCh.length, useArabicIndic: useAr)}',
                    style: TextStyle(
                      fontFamily: AppTypography.uiFont,
                      fontSize: 12,
                      color: p.inkMuted,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
