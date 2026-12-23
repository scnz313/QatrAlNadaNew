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

/// Diacritic-insensitive, hamza-normalized full-text search across Matn, Sharh, and Titles.
class SearchScreen extends ConsumerStatefulWidget {
  final void Function(int chapterIndex, {String? highlightQuery}) onOpenChapter;

  const SearchScreen({
    super.key,
    required this.onOpenChapter,
  });

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  SearchScope _scope = SearchScope.all;
  String _activeQuery = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _applyQuery(String value, {bool saveToHistory = false}) {
    final trimmed = value.trim();
    if (_controller.text != value) {
      _controller.text = value;
      _controller.selection = TextSelection.collapsed(offset: value.length);
    }
    setState(() => _activeQuery = trimmed);
    if (saveToHistory && trimmed.length >= 2) {
      ref.read(recentSearchesProvider.notifier).addQuery(trimmed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final chaptersAsync = ref.watch(chaptersProvider);
    final recentSearches = ref.watch(recentSearchesProvider);
    final settings = ref.watch(readerSettingsProvider);
    final useAr = settings.useArabicNumerals;

    return PaperTextureBackground(
      enabled: settings.showPaperTexture,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppSpacing.maxShellContentWidth,
          ),
          child: Column(
            children: [
              // Sticky Search Header
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.md,
                  AppSpacing.md,
                  AppSpacing.xs,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'البحث في الكتاب',
                      style: TextStyle(
                        fontFamily: AppTypography.uiFont,
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: p.ink,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'بحث ذكي يتجاهل التشكيل ويوحّد الهمزات تلقائياً',
                      style: TextStyle(
                        fontFamily: AppTypography.uiFont,
                        fontSize: 12.5,
                        color: p.inkMuted,
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _controller,
                      textInputAction: TextInputAction.search,
                      onChanged: (val) => setState(() => _activeQuery = val.trim()),
                      onSubmitted: (val) => _applyQuery(val, saveToHistory: true),
                      decoration: InputDecoration(
                        hintText: 'ابحث في المتن أو الشرح أو العناوين...',
                        prefixIcon: Icon(Icons.search_rounded, color: p.dewInk),
                        suffixIcon: _activeQuery.isNotEmpty
                            ? IconButton(
                                tooltip: 'مسح البحث',
                                onPressed: () => _applyQuery(''),
                                icon: Icon(
                                  Icons.clear_rounded,
                                  color: p.inkSubtle,
                                ),
                              )
                            : null,
                      ),
                    ),
                    const SizedBox(height: 12),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: SearchScope.values.map((scope) {
                          final selected = _scope == scope;
                          return Padding(
                            padding: const EdgeInsets.only(left: 8),
                            child: ChoiceChip(
                              label: Text(scope.labelAr),
                              selected: selected,
                              onSelected: (_) => setState(() => _scope = scope),
                              selectedColor: p.dewInk,
                              backgroundColor: p.surface,
                              showCheckmark: false,
                              side: BorderSide(
                                color: selected ? p.dewInk : p.hairline,
                              ),
                              labelStyle: TextStyle(
                                fontFamily: AppTypography.uiFont,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: selected ? p.onDewInk : p.ink,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 6),
              const Divider(height: 1),

              Expanded(
                child: chaptersAsync.when(
                  loading: () => const AppLoadingState(),
                  error: (_, __) => AppEmptyState(
                    icon: Icons.error_outline_rounded,
                    title: 'تعذّر البحث الآن',
                    message: 'يرجى إعادة تحميل نص الكتاب.',
                    actionLabel: 'إعادة المحاولة',
                    onAction: () => ref.invalidate(chaptersProvider),
                  ),
                  data: (chapters) {
                    if (_activeQuery.isEmpty) {
                      return _buildDiscoveryState(
                        context,
                        ref,
                        recentSearches,
                      );
                    }

                    final results = ref.read(bookRepositoryProvider).search(
                          chapters: chapters,
                          query: _activeQuery,
                          scope: _scope,
                        );

                    if (results.isEmpty) {
                      return AppEmptyState(
                        icon: Icons.search_off_rounded,
                        title: 'لا توجد نتائج مطابقة',
                        message:
                            'لم يُعثر على «$_activeQuery» ضمن نطاق «${_scope.labelAr}». جرّب لفظاً أبسط أو غيّر نطاق البحث إلى «الكل».',
                        actionLabel:
                            _scope != SearchScope.all ? 'البحث في الكل' : null,
                        onAction: _scope != SearchScope.all
                            ? () => setState(() => _scope = SearchScope.all)
                            : null,
                      );
                    }

                    final totalHits = results.fold<int>(
                      0,
                      (sum, r) => sum + r.matchCount,
                    );

                    return ListView.separated(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.md,
                        AppSpacing.sm,
                        AppSpacing.md,
                        AppSpacing.xxxl,
                      ),
                      itemCount: results.length + 1,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, idx) {
                        if (idx == 0) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 4,
                            ),
                            child: Text(
                              'عُثر على ${ArabicTextUtils.formatMatchesCount(totalHits, useArabicIndic: useAr)} في ${ArabicTextUtils.formatChaptersCount(results.length, useArabicIndic: useAr)}',
                              style: TextStyle(
                                fontFamily: AppTypography.uiFont,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: p.dewInk,
                              ),
                            ),
                          );
                        }

                        final item = results[idx - 1];
                        return _SearchResultCard(
                          item: item,
                          query: _activeQuery,
                          useArabicDigits: useAr,
                          onTap: () {
                            ref
                                .read(recentSearchesProvider.notifier)
                                .addQuery(_activeQuery);
                            widget.onOpenChapter(
                              item.chapter.index,
                              highlightQuery: _activeQuery,
                            );
                          },
                        )
                            .animate()
                            .fadeIn(
                              delay: ((idx - 1).clamp(0, 6) * 35).ms,
                              duration: 260.ms,
                            );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDiscoveryState(
    BuildContext context,
    WidgetRef ref,
    List<String> recentSearches,
  ) {
    final p = context.palette;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        if (recentSearches.isNotEmpty) ...[
          SectionHeader(
            title: 'عمليات البحث السابقة',
            actionLabel: 'مسح الكل',
            onAction: () => ref.read(recentSearchesProvider.notifier).clear(),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: recentSearches.map((term) {
              return InputChip(
                label: Text(term),
                avatar: Icon(Icons.history_rounded, size: 16, color: p.inkMuted),
                onPressed: () => _applyQuery(term, saveToHistory: true),
                onDeleted: () =>
                    ref.read(recentSearchesProvider.notifier).removeQuery(term),
                deleteIconColor: p.inkSubtle,
              );
            }).toList(),
          ),
          const SizedBox(height: 24),
        ],
        const SectionHeader(title: 'موضوعات ومصطلحات نحوية مقترحة'),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 9,
          children: BookCatalog.suggestedSearchTerms.map((term) {
            return ActionChip(
              label: Text(
                term,
                style: TextStyle(
                  fontFamily: AppTypography.classicReadingFont,
                  fontSize: 15.5,
                  color: p.ink,
                ),
              ),
              backgroundColor: p.surface,
              side: BorderSide(color: p.hairline),
              onPressed: () => _applyQuery(term, saveToHistory: true),
            );
          }).toList(),
        ),
        const SizedBox(height: 28),
        ArabicCard(
          color: p.dewWash.withValues(alpha: 0.5),
          borderColor: p.dewInk.withValues(alpha: 0.2),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.tips_and_updates_outlined, size: 20, color: p.dewInk),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'تلميح للبحث الدقيق',
                      style: TextStyle(
                        fontFamily: AppTypography.uiFont,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: p.dewInk,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'يمكنك البحث دون تشكيل مثل «المبتدا» أو «ان واخواتها» أو «المستثنى»، وتخصيص البحث في «المتن» وحده للوصول السريع إلى القاعدة النحوية.',
                      style: TextStyle(
                        fontFamily: AppTypography.uiFont,
                        fontSize: 12.5,
                        color: p.inkMuted,
                        height: 1.55,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SearchResultCard extends StatelessWidget {
  final SearchResultItem item;
  final String query;
  final bool useArabicDigits;
  final VoidCallback onTap;

  const _SearchResultCard({
    required this.item,
    required this.query,
    required this.useArabicDigits,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final part = BookCatalog.partForChapterId(item.chapter.id);

    return ArabicCard(
      padding: const EdgeInsets.all(15),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ChapterIndexBadge(
                label: ArabicTextUtils.formatNumber(
                  item.chapter.id,
                  useArabicIndic: useArabicDigits,
                ),
                size: 32,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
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
                    Text.rich(
                      TextSpan(
                        children: ArabicTextUtils.buildHighlightedSpans(
                          text: item.chapter.title,
                          query: query,
                          baseStyle: TextStyle(
                            fontFamily: AppTypography.classicReadingFont,
                            fontSize: 17.5,
                            fontWeight: FontWeight.w700,
                            color: p.ink,
                            height: 1.35,
                          ),
                          highlightStyle: TextStyle(
                            fontFamily: AppTypography.classicReadingFont,
                            fontSize: 17.5,
                            fontWeight: FontWeight.w700,
                            color: p.searchMatchInk,
                            backgroundColor: p.searchMatchBg,
                            height: 1.35,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: p.dewWash,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  ArabicTextUtils.formatNumber(
                    item.matchCount,
                    useArabicIndic: useArabicDigits,
                  ),
                  style: TextStyle(
                    fontFamily: AppTypography.uiFont,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: p.dewInk,
                  ),
                ),
              ),
            ],
          ),
          if (item.snippet.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text.rich(
              TextSpan(
                children: ArabicTextUtils.buildHighlightedSpans(
                  text: item.snippet,
                  query: query,
                  baseStyle: TextStyle(
                    fontFamily: AppTypography.classicReadingFont,
                    fontSize: 15.5,
                    color: p.inkMuted,
                    height: 1.75,
                  ),
                  highlightStyle: TextStyle(
                    fontFamily: AppTypography.classicReadingFont,
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    color: p.searchMatchInk,
                    backgroundColor: p.searchMatchBg,
                    height: 1.75,
                  ),
                ),
              ),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            children: [
              if (item.matchedTitle) _tag(p, 'العنوان', p.brassWash, p.ink),
              if (item.matchedInMatn) _tag(p, 'المتن', p.matnWash, p.matnRubric),
              if (item.matchedInSharh) _tag(p, 'الشرح', p.dewWash, p.dewInk),
            ],
          ),
        ],
      ),
    );
  }

  Widget _tag(QatrPalette p, String label, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: AppTypography.uiFont,
          fontSize: 10.5,
          fontWeight: FontWeight.w600,
          color: fg,
        ),
      ),
    );
  }
}
