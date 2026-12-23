import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design/app_colors.dart';
import '../../core/design/app_typography.dart';
import '../../core/utils/arabic_text_utils.dart';
import '../../core/widgets/agy_primitives.dart';
import '../../data/book_catalog.dart';
import '../../data/models/book_models.dart';
import '../../state/providers.dart';

/// Pure Antigravity Mobile-style Search page: circular back button + pill search bar,
/// segmented scope pills, flat result rows with subtle blue match highlights.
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
    final useAr = ref.watch(readerSettingsProvider).useArabicNumerals;

    return Scaffold(
      backgroundColor: p.canvas,
      body: SafeArea(
        child: Column(
          children: [
            // Minimal header with circular back button + pill search input
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
              child: Row(
                children: [
                  AgyCircleButton(
                    icon: Icons.arrow_back_rounded,
                    tooltip: 'رجوع',
                    size: 38,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      autofocus: true,
                      textInputAction: TextInputAction.search,
                      onChanged: (v) => setState(() => _activeQuery = v.trim()),
                      onSubmitted: (v) => _applyQuery(v, saveToHistory: true),
                      style: TextStyle(
                        fontFamily: AppTypography.uiFont,
                        fontSize: 14.5,
                        color: p.ink,
                      ),
                      decoration: InputDecoration(
                        hintText: 'ابحث في المتن أو الشرح...',
                        prefixIcon: Icon(
                          Icons.search_rounded,
                          size: 19,
                          color: p.inkMuted,
                        ),
                        suffixIcon: _activeQuery.isNotEmpty
                            ? IconButton(
                                tooltip: 'مسح',
                                onPressed: () => _applyQuery(''),
                                icon: Icon(
                                  Icons.close_rounded,
                                  size: 18,
                                  color: p.inkMuted,
                                ),
                              )
                            : null,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Minimal scope pill selector (scrollable on narrow phones)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(16, 2, 16, 10),
                child: Row(
                  children: SearchScope.values.map((scope) {
                    final selected = _scope == scope;
                    return Padding(
                      padding: const EdgeInsetsDirectional.only(end: 6),
                      child: Material(
                        color: selected ? p.surfacePressed : Colors.transparent,
                        shape: StadiumBorder(
                          side: BorderSide(
                            color: selected ? p.border : p.divider,
                          ),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () => setState(() => _scope = scope),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            child: Text(
                              scope.labelAr,
                              style: TextStyle(
                                fontFamily: AppTypography.uiFont,
                                fontSize: 12.5,
                                fontWeight: selected
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                                color: selected ? p.ink : p.inkMuted,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
            Divider(height: 0.75, color: p.divider),

            Expanded(
              child: chaptersAsync.when(
                loading: () => const AgyLoadingState(),
                error: (_, __) => AgyEmptyState(
                  icon: Icons.error_outline_rounded,
                  title: 'تعذّر البحث',
                  message: 'يرجى المحاولة مجدداً.',
                  actionLabel: 'إعادة المحاولة',
                  onAction: () => ref.invalidate(chaptersProvider),
                ),
                data: (chapters) {
                  if (_activeQuery.isEmpty) {
                    return ListView(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
                      children: [
                        if (recentSearches.isNotEmpty) ...[
                          AgySectionLabel(
                            'الأخيرة',
                            trailing: 'مسح',
                            onTrailingTap: () => ref
                                .read(recentSearchesProvider.notifier)
                                .clear(),
                          ),
                          AgyGroupedCard(
                            color: p.surface,
                            children: recentSearches
                                .map(
                                  (term) => ListTile(
                                    dense: true,
                                    leading: Icon(
                                      Icons.history_rounded,
                                      size: 17,
                                      color: p.inkSubtle,
                                    ),
                                    title: Text(
                                      term,
                                      style: TextStyle(
                                        fontFamily: AppTypography.uiFont,
                                        fontSize: 14,
                                        color: p.ink,
                                      ),
                                    ),
                                    trailing: IconButton(
                                      icon: Icon(
                                        Icons.close_rounded,
                                        size: 16,
                                        color: p.inkSubtle,
                                      ),
                                      onPressed: () => ref
                                          .read(recentSearchesProvider.notifier)
                                          .removeQuery(term),
                                    ),
                                    onTap: () =>
                                        _applyQuery(term, saveToHistory: true),
                                  ),
                                )
                                .toList(),
                          ),
                        ],
                        const AgySectionLabel('موضوعات شائعة'),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: BookCatalog.suggestedSearchTerms.map((term) {
                            return InkWell(
                              borderRadius: BorderRadius.circular(999),
                              onTap: () =>
                                  _applyQuery(term, saveToHistory: true),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 13,
                                  vertical: 7,
                                ),
                                decoration: BoxDecoration(
                                  color: p.surface,
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(color: p.border),
                                ),
                                child: Text(
                                  term,
                                  style: TextStyle(
                                    fontFamily: AppTypography.uiFont,
                                    fontSize: 13,
                                    color: p.ink,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    );
                  }

                  final results = ref.read(bookRepositoryProvider).search(
                        chapters: chapters,
                        query: _activeQuery,
                        scope: _scope,
                      );

                  if (results.isEmpty) {
                    return AgyEmptyState(
                      icon: Icons.search_off_rounded,
                      title: 'لا توجد نتائج',
                      message: 'لم يُعثر على «$_activeQuery» ضمن نطاق ${_scope.labelAr}.',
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
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 32),
                    itemCount: results.length + 1,
                    separatorBuilder: (_, idx) => idx == 0
                        ? const SizedBox(height: 6)
                        : Divider(height: 0.75, color: p.divider),
                    itemBuilder: (context, idx) {
                      if (idx == 0) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Text(
                            '${ArabicTextUtils.formatMatchesCount(totalHits, useArabicIndic: useAr)} في ${ArabicTextUtils.formatChaptersCount(results.length, useArabicIndic: useAr)}',
                            style: TextStyle(
                              fontFamily: AppTypography.uiFont,
                              fontSize: 12,
                              color: p.inkMuted,
                            ),
                          ),
                        );
                      }

                      final item = results[idx - 1];
                      return InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: () {
                          ref
                              .read(recentSearchesProvider.notifier)
                              .addQuery(_activeQuery);
                          widget.onOpenChapter(
                            item.chapter.index,
                            highlightQuery: _activeQuery,
                          );
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 12,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text.rich(
                                      TextSpan(
                                        children: ArabicTextUtils
                                            .buildHighlightedSpans(
                                          text: item.chapter.title,
                                          query: _activeQuery,
                                          baseStyle: TextStyle(
                                            fontFamily: AppTypography.uiFont,
                                            fontSize: 14.5,
                                            fontWeight: FontWeight.w600,
                                            color: p.ink,
                                          ),
                                          highlightStyle: TextStyle(
                                            fontFamily: AppTypography.uiFont,
                                            fontSize: 14.5,
                                            fontWeight: FontWeight.w700,
                                            color: p.searchMatchInk,
                                            backgroundColor: p.searchMatchBg,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    ArabicTextUtils.formatNumber(
                                      item.matchCount,
                                      useArabicIndic: useAr,
                                    ),
                                    style: TextStyle(
                                      fontFamily: AppTypography.uiFont,
                                      fontSize: 12,
                                      color: p.inkSubtle,
                                    ),
                                  ),
                                ],
                              ),
                              if (item.snippet.isNotEmpty) ...[
                                const SizedBox(height: 5),
                                Text.rich(
                                  TextSpan(
                                    children:
                                        ArabicTextUtils.buildHighlightedSpans(
                                      text: item.snippet,
                                      query: _activeQuery,
                                      baseStyle: TextStyle(
                                        fontFamily:
                                            AppTypography.classicReadingFont,
                                        fontSize: 15,
                                        color: p.inkMuted,
                                        height: 1.7,
                                      ),
                                      highlightStyle: TextStyle(
                                        fontFamily:
                                            AppTypography.classicReadingFont,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                        color: p.searchMatchInk,
                                        backgroundColor: p.searchMatchBg,
                                        height: 1.7,
                                      ),
                                    ),
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
