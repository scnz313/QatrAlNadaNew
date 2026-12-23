import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design/app_colors.dart';
import '../../core/design/app_spacing.dart';
import '../../core/design/app_typography.dart';
import '../../core/utils/arabic_text_utils.dart';
import '../../core/widgets/app_empty_state.dart';
import '../../core/widgets/arabic_card.dart';
import '../../core/widgets/islamic_ornaments.dart';
import '../../core/widgets/section_header.dart';
import '../../data/book_catalog.dart';
import '../../data/models/book_models.dart';
import '../../state/providers.dart';
import '../chapters/toc_sheet_and_screen.dart';

/// Redesigned v3.0 editorial Home Screen anchored around Sharḥ Qaṭr al-Nadā.
class HomeScreen extends ConsumerWidget {
  final void Function(int chapterIndex, {String? highlightQuery}) onOpenChapter;
  final VoidCallback onOpenSearch;
  final VoidCallback onOpenBookOverview;
  final VoidCallback onOpenMatnOnlyReader;

  const HomeScreen({
    super.key,
    required this.onOpenChapter,
    required this.onOpenSearch,
    required this.onOpenBookOverview,
    required this.onOpenMatnOnlyReader,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final chaptersAsync = ref.watch(chaptersProvider);
    final progress = ref.watch(readingProgressProvider);
    final history = ref.watch(readingHistoryProvider);
    final settings = ref.watch(readerSettingsProvider);
    final useAr = settings.useArabicNumerals;

    return PaperTextureBackground(
      enabled: settings.showPaperTexture,
      child: chaptersAsync.when(
        loading: () => const AppLoadingState(),
        error: (err, _) => AppEmptyState(
          icon: Icons.menu_book_outlined,
          title: 'تعذّر فتح متن الكتاب',
          message: 'لم نتمكن من تحميل ملف الكتاب المحلي. يرجى المحاولة مجدداً.',
          actionLabel: 'إعادة المحاولة',
          onAction: () => ref.invalidate(chaptersProvider),
        ),
        data: (chapters) {
          final lastIdx =
              progress.lastChapterIndex.clamp(0, chapters.length - 1);
          final lastChapter = chapters[lastIdx];
          final hasStarted =
              history.isNotEmpty || progress.lastChapterFraction > 0.01;
          final totalWords =
              chapters.fold<int>(0, (sum, c) => sum + c.wordCount);
          final overallPercent = chapters.isEmpty
              ? 0.0
              : (progress.completedChapters.length / chapters.length)
                  .clamp(0.0, 1.0);

          return CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.md,
                  AppSpacing.md,
                  AppSpacing.xxxl,
                ),
                sliver: SliverToBoxAdapter(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: AppSpacing.maxShellContentWidth,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Subtle top editorial greeting bar
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
                                  style: TextStyle(
                                    fontFamily: AppTypography.classicReadingFont,
                                    fontSize: 16,
                                    color: p.inkMuted,
                                  ),
                                ),
                              ),
                              IconButton(
                                tooltip: 'تغيير المظهر',
                                onPressed: () => _cycleTheme(ref, settings.themeMode),
                                style: IconButton.styleFrom(
                                  backgroundColor: p.surface,
                                  side: BorderSide(color: p.hairline),
                                ),
                                icon: Icon(
                                  settings.themeMode.icon,
                                  size: 19,
                                  color: p.dewInk,
                                ),
                              ),
                              const SizedBox(width: 8),
                              IconButton(
                                tooltip: 'الفهرس الكامل',
                                onPressed: () => showTableOfContentsSheet(
                                  context: context,
                                  currentChapterIndex: lastIdx,
                                  onSelectChapter: onOpenChapter,
                                ),
                                style: IconButton.styleFrom(
                                  backgroundColor: p.surface,
                                  side: BorderSide(color: p.hairline),
                                ),
                                icon: Icon(
                                  Icons.format_list_bulleted_rounded,
                                  size: 20,
                                  color: p.dewInk,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),

                          // Hero Book Masthead Banner
                          QatrHeroBanner(
                            subtitle:
                                '${BookCatalog.authorShortAr}  ·  ${BookCatalog.authorYearsAr}',
                            onTapBookInfo: onOpenBookOverview,
                            bottomContent: _ContinueReadingBar(
                              chapter: lastChapter,
                              hasStarted: hasStarted,
                              fraction: progress.lastChapterFraction,
                              useArabicDigits: useAr,
                              onTap: () => onOpenChapter(lastIdx),
                            ),
                          )
                              .animate()
                              .fadeIn(duration: 360.ms)
                              .slideY(begin: 0.04, curve: Curves.easeOutCubic),

                          const SizedBox(height: 18),

                          // Book Metrics Strip
                          _StatsStrip(
                            totalChapters: chapters.length,
                            completedCount: progress.completedChapters.length,
                            totalWords: totalWords,
                            overallPercent: overallPercent,
                            useArabicDigits: useAr,
                          )
                              .animate()
                              .fadeIn(delay: 80.ms, duration: 360.ms),

                          const SizedBox(height: 18),

                          // Quick Action Chips
                          _QuickActionsRow(
                            onToc: () => showTableOfContentsSheet(
                              context: context,
                              currentChapterIndex: lastIdx,
                              onSelectChapter: onOpenChapter,
                            ),
                            onMatnMode: onOpenMatnOnlyReader,
                            onSearch: onOpenSearch,
                            onOverview: onOpenBookOverview,
                          )
                              .animate()
                              .fadeIn(delay: 120.ms, duration: 360.ms),

                          // Recently Read horizontal rail
                          if (history.isNotEmpty) ...[
                            const SizedBox(height: 24),
                            SectionHeader(
                              title: 'قرأتَ مؤخراً',
                              trailingMeta: ArabicTextUtils.formatChaptersCount(
                                history.length,
                                useArabicIndic: useAr,
                              ),
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              height: 124,
                              child: ListView.separated(
                                scrollDirection: Axis.horizontal,
                                itemCount: history.length.clamp(0, 8),
                                separatorBuilder: (_, __) =>
                                    const SizedBox(width: 10),
                                itemBuilder: (context, idx) {
                                  final item = history[idx];
                                  if (item.chapterIndex < 0 ||
                                      item.chapterIndex >= chapters.length) {
                                    return const SizedBox.shrink();
                                  }
                                  final ch = chapters[item.chapterIndex];
                                  final part =
                                      BookCatalog.partForChapterId(ch.id);
                                  return SizedBox(
                                    width: 215,
                                    child: ArabicCard(
                                      padding: const EdgeInsets.all(14),
                                      onTap: () => onOpenChapter(ch.index),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  part.title,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: TextStyle(
                                                    fontFamily:
                                                        AppTypography.uiFont,
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.w600,
                                                    color: p.matnRubric,
                                                  ),
                                                ),
                                              ),
                                              Text(
                                                '${ArabicTextUtils.formatNumber((item.progress * 100).round(), useArabicIndic: useAr)}٪',
                                                style: TextStyle(
                                                  fontFamily:
                                                      AppTypography.uiFont,
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w700,
                                                  color: p.dewInk,
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 6),
                                          Expanded(
                                            child: Text(
                                              ch.title,
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontFamily: AppTypography
                                                    .classicReadingFont,
                                                fontSize: 16.5,
                                                fontWeight: FontWeight.w700,
                                                color: p.ink,
                                                height: 1.35,
                                              ),
                                            ),
                                          ),
                                          ClipRRect(
                                            borderRadius:
                                                BorderRadius.circular(999),
                                            child: LinearProgressIndicator(
                                              value: item.progress
                                                  .clamp(0.04, 1.0),
                                              minHeight: 3.5,
                                              backgroundColor: p.hairline,
                                              color: p.dewInk,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],

                          const SizedBox(height: 26),
                          SectionHeader(
                            title: 'أبواب الكتاب الكبرى',
                            actionLabel: 'الفهرس الكامل',
                            onAction: () => showTableOfContentsSheet(
                              context: context,
                              currentChapterIndex: lastIdx,
                              onSelectChapter: onOpenChapter,
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Responsive 1-col / 2-col grid of the 10 authentic Major Parts
                          LayoutBuilder(
                            builder: (context, constraints) {
                              final isWide = constraints.maxWidth >= 560;
                              final crossCount = isWide ? 2 : 1;
                              final itemWidth = isWide
                                  ? (constraints.maxWidth - 12) / 2
                                  : constraints.maxWidth;

                              return Wrap(
                                spacing: 12,
                                runSpacing: 12,
                                children: BookCatalog.parts.map((part) {
                                  final partChapters = chapters
                                      .where((c) =>
                                          c.meta.partNumber == part.number)
                                      .toList();
                                  final doneCount = partChapters
                                      .where((c) => progress.completedChapters
                                          .contains(c.index))
                                      .length;
                                  final partFraction = partChapters.isEmpty
                                      ? 0.0
                                      : doneCount / partChapters.length;

                                  return SizedBox(
                                    width: crossCount == 2
                                        ? itemWidth
                                        : double.infinity,
                                    child: _PartCard(
                                      part: part,
                                      doneCount: doneCount,
                                      fraction: partFraction,
                                      useArabicDigits: useAr,
                                      onTap: () => showTableOfContentsSheet(
                                        context: context,
                                        currentChapterIndex: lastIdx,
                                        initialExpandedPart: part.number,
                                        onSelectChapter: onOpenChapter,
                                      ),
                                    ),
                                  );
                                }).toList(),
                              );
                            },
                          ),

                          const SizedBox(height: 28),
                          const OrnamentalRule(),
                          const SizedBox(height: 6),
                          // Authentic opening line quote from Ibn Hisham's Muqaddima
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: Column(
                              children: [
                                Text(
                                  '«الْحَمْدُ لِلَّهِ رَافِعِ الدَّرَجَاتِ لِمَنِ انْخَفَضَ لِجَلَالِهِ، وَفَاتِحِ الْبَرَكَاتِ لِمَنِ انْتَصَبَ لِشُكْرِ فَضَائِلِهِ»',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontFamily: AppTypography.classicReadingFont,
                                    fontSize: 16.5,
                                    color: p.inkMuted,
                                    height: 1.8,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'من مقدمة المصنف · شرح قطر الندى',
                                  style: TextStyle(
                                    fontFamily: AppTypography.uiFont,
                                    fontSize: 11.5,
                                    color: p.inkSubtle,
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
          );
        },
      ),
    );
  }

  void _cycleTheme(WidgetRef ref, ReadingThemeMode current) {
    const values = ReadingThemeMode.values;
    final next = values[(values.indexOf(current) + 1) % values.length];
    ref.read(readerSettingsProvider.notifier).setThemeMode(next);
  }
}

class _ContinueReadingBar extends StatelessWidget {
  final BookChapter chapter;
  final bool hasStarted;
  final double fraction;
  final bool useArabicDigits;
  final VoidCallback onTap;

  const _ContinueReadingBar({
    required this.chapter,
    required this.hasStarted,
    required this.fraction,
    required this.useArabicDigits,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final pct = ArabicTextUtils.formatNumber(
      (fraction * 100).round(),
      useArabicIndic: useArabicDigits,
    );

    return Material(
      color: p.heroInk.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: p.heroInk.withValues(alpha: 0.2),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: p.brassAccent,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(
                  hasStarted ? Icons.auto_stories_rounded : Icons.play_arrow_rounded,
                  color: const Color(0xFF1A140B),
                  size: 21,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      hasStarted
                          ? 'مواصلة القراءة · $pct٪ من الفصل'
                          : 'ابدأ قراءة الكتاب من المقدمة',
                      style: TextStyle(
                        fontFamily: AppTypography.uiFont,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: p.heroMuted,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      chapter.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: AppTypography.classicReadingFont,
                        fontSize: 16.5,
                        fontWeight: FontWeight.w700,
                        color: p.heroInk,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_rounded, color: p.heroInk, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatsStrip extends StatelessWidget {
  final int totalChapters;
  final int completedCount;
  final int totalWords;
  final double overallPercent;
  final bool useArabicDigits;

  const _StatsStrip({
    required this.totalChapters,
    required this.completedCount,
    required this.totalWords,
    required this.overallPercent,
    required this.useArabicDigits,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return ArabicCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      child: Row(
        children: [
          _StatCell(
            value: ArabicTextUtils.formatNumber(10, useArabicIndic: useArabicDigits),
            label: 'أبواب كبرى',
          ),
          _verticalDivider(p.hairline),
          _StatCell(
            value: ArabicTextUtils.formatNumber(
              totalChapters,
              useArabicIndic: useArabicDigits,
            ),
            label: 'فصلاً ومسألة',
          ),
          _verticalDivider(p.hairline),
          _StatCell(
            value: ArabicTextUtils.formatCount(
              totalWords,
              useArabicIndic: useArabicDigits,
            ),
            label: 'كلمة مشكولة',
          ),
          _verticalDivider(p.hairline),
          _StatCell(
            value:
                '${ArabicTextUtils.formatNumber((overallPercent * 100).round(), useArabicIndic: useArabicDigits)}٪',
            label:
                '${ArabicTextUtils.formatNumber(completedCount, useArabicIndic: useArabicDigits)} مقروء',
            accentColor: p.dewInk,
          ),
        ],
      ),
    );
  }

  Widget _verticalDivider(Color color) {
    return Container(width: 1, height: 30, color: color);
  }
}

class _StatCell extends StatelessWidget {
  final String value;
  final String label;
  final Color? accentColor;

  const _StatCell({
    required this.value,
    required this.label,
    this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontFamily: AppTypography.uiFont,
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: accentColor ?? p.ink,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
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
    );
  }
}

class _QuickActionsRow extends StatelessWidget {
  final VoidCallback onToc;
  final VoidCallback onMatnMode;
  final VoidCallback onSearch;
  final VoidCallback onOverview;

  const _QuickActionsRow({
    required this.onToc,
    required this.onMatnMode,
    required this.onSearch,
    required this.onOverview,
  });

  @override
  Widget build(BuildContext context) {
    final actions = [
      (Icons.format_list_numbered_rtl_rounded, 'الفهرس', onToc),
      (Icons.bookmark_border_rounded, 'مراجعة المتن', onMatnMode),
      (Icons.search_rounded, 'بحث', onSearch),
      (Icons.history_edu_rounded, 'عن الكتاب', onOverview),
    ];

    return Row(
      children: [
        for (int i = 0; i < actions.length; i++) ...[
          Expanded(
            child: _QuickActionTile(
              icon: actions[i].$1,
              label: actions[i].$2,
              onTap: actions[i].$3,
            ),
          ),
          if (i < actions.length - 1) const SizedBox(width: 8),
        ],
      ],
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickActionTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return ArabicCard(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
      onTap: onTap,
      child: Column(
        children: [
          Icon(icon, size: 21, color: p.dewInk),
          const SizedBox(height: 6),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: AppTypography.uiFont,
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: p.ink,
            ),
          ),
        ],
      ),
    );
  }
}

class _PartCard extends StatelessWidget {
  final BookPart part;
  final int doneCount;
  final double fraction;
  final bool useArabicDigits;
  final VoidCallback onTap;

  const _PartCard({
    required this.part,
    required this.doneCount,
    required this.fraction,
    required this.useArabicDigits,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final doneLabel = ArabicTextUtils.formatNumber(
      doneCount,
      useArabicIndic: useArabicDigits,
    );
    final totalLabel = ArabicTextUtils.formatNumber(
      part.chapterCount,
      useArabicIndic: useArabicDigits,
    );

    return ArabicCard(
      padding: const EdgeInsets.all(15),
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: fraction >= 1.0 ? p.dewWash : p.brassWash,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: fraction >= 1.0
                    ? p.dewInk.withValues(alpha: 0.4)
                    : p.brassAccent.withValues(alpha: 0.35),
              ),
            ),
            child: Center(
              child: Text(
                ArabicTextUtils.formatNumber(
                  part.number,
                  useArabicIndic: useArabicDigits,
                ),
                style: TextStyle(
                  fontFamily: AppTypography.uiFont,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: fraction >= 1.0 ? p.dewInk : p.ink,
                ),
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
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: p.ink,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  part.subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: AppTypography.uiFont,
                    fontSize: 12.2,
                    color: p.inkMuted,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: fraction,
                          minHeight: 3.5,
                          backgroundColor: p.hairline,
                          color: fraction >= 1.0 ? p.dewInk : p.brassAccent,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'أُنجز $doneLabel من $totalLabel',
                      style: TextStyle(
                        fontFamily: AppTypography.uiFont,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: p.inkSubtle,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 4),
          Icon(
            Icons.chevron_right_rounded,
            size: 20,
            color: p.inkSubtle,
          ),
        ],
      ),
    );
  }
}
