import 'package:material_ui/material_ui.dart';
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
import '../reader/widgets/highlight_note_dialog.dart';
import 'flashcards_screen.dart';

enum _NoteKindFilter { all, highlights, notes }

/// Minimal Antigravity-style Library screen with:
/// - Bookmarks (with Undo)
/// - Full Notes & Highlights v2 Hub (search, type/color/tag filters, inline edit,
///   standalone chapter notes, Undo on delete, scroll-to-exact-quote, Markdown/JSON export & import)
/// - Progress + Recently Read History
class LibraryScreen extends ConsumerStatefulWidget {
  final int initialTab;
  final void Function(
    int chapterIndex, {
    String? highlightQuery,
    String? targetHighlightId,
    int? targetParagraphIndex,
  }) onOpenChapter;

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
  final TextEditingController _notesSearchController = TextEditingController();
  String _notesQuery = '';
  _NoteKindFilter _kindFilter = _NoteKindFilter.all;
  String? _colorFilter;
  String? _tagFilter;

  @override
  void initState() {
    super.initState();
    _tabIndex = widget.initialTab.clamp(0, 2);
  }

  @override
  void dispose() {
    _notesSearchController.dispose();
    super.dispose();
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
                  Expanded(
                    child: Text(
                      t.library,
                      style: TextStyle(
                        fontFamily: AppTypography.uiFont,
                        fontSize: 16.5,
                        fontWeight: FontWeight.w600,
                        color: p.ink,
                      ),
                    ),
                  ),
                  AgyCircleButton(
                    icon: Icons.style_outlined,
                    tooltip: t.studyFlashcards,
                    size: 36,
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => FlashcardsScreen(
                            onOpenChapter: (idx, {targetHighlightId}) {
                              widget.onOpenChapter(
                                idx,
                                targetHighlightId: targetHighlightId,
                              );
                            },
                          ),
                        ),
                      );
                    },
                  ),
                  if (_tabIndex == 1) ...[
                    const SizedBox(width: 8),
                    chaptersAsync.maybeWhen(
                      data: (chapters) => Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AgyCircleButton(
                            icon: Icons.note_add_outlined,
                            tooltip: t.addChapterNoteTitle,
                            size: 36,
                            onPressed: () => _openNewNotePicker(chapters, t),
                          ),
                          const SizedBox(width: 8),
                          PopupMenuButton<String>(
                            tooltip: t.exportLabel,
                            offset: const Offset(0, 42),
                            onSelected: (action) =>
                                _handleNotesMenu(action, chapters, t),
                            child: AbsorbPointer(
                              child: AgyCircleButton(
                                icon: Icons.ios_share_rounded,
                                tooltip: t.exportLabel,
                                size: 36,
                                useTooltip: false,
                                onPressed: () {},
                              ),
                            ),
                            itemBuilder: (_) => [
                              PopupMenuItem(
                                value: 'md',
                                child: Text(t.copyMarkdownLabel),
                              ),
                              PopupMenuItem(
                                value: 'json',
                                child: Text(t.copyJsonLabel),
                              ),
                              const PopupMenuDivider(),
                              PopupMenuItem(
                                value: 'import',
                                child: Text(t.importJsonLabel),
                              ),
                            ],
                          ),
                        ],
                      ),
                      orElse: () => const SizedBox.shrink(),
                    ),
                  ],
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
        .where(
            (bm) => bm.chapterIndex >= 0 && bm.chapterIndex < chapters.length)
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
                  t.chapterTitle(ch),
                  textDirection: t.lang.textDirection,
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

  String _normalizeColor(String token) {
    return switch (token) {
      'sage' => 'green',
      'rose' => 'red',
      _ => kHighlightColorTokens.contains(token) ? token : 'amber',
    };
  }

  Widget _highlightsView(
    List<BookChapter> chapters,
    bool useAr,
    AppStrings t,
  ) {
    final p = context.palette;
    final allItems = ref
        .watch(highlightsProvider)
        .where((h) => h.chapterIndex >= 0 && h.chapterIndex < chapters.length)
        .toList();

    if (allItems.isEmpty) {
      return AgyEmptyState(
        icon: Icons.border_color_outlined,
        title: t.emptyHighlightsTitle,
        message: t.emptyHighlightsBody,
        actionLabel: t.addChapterNoteTitle,
        onAction: () => _openNewNotePicker(chapters, t),
      );
    }

    final normQ = ArabicTextUtils.normalizeForSearch(_notesQuery).trim();
    final filtered = allItems.where((h) {
      if (_kindFilter == _NoteKindFilter.highlights && h.isStandalone) {
        return false;
      }
      if (_kindFilter == _NoteKindFilter.notes && !h.isStandalone) {
        return false;
      }
      if (_colorFilter != null &&
          _normalizeColor(h.colorToken) != _colorFilter) {
        return false;
      }
      if (_tagFilter != null && !h.tags.contains(_tagFilter)) {
        return false;
      }
      if (normQ.isNotEmpty) {
        final ch = chapters[h.chapterIndex];
        final hay = ArabicTextUtils.normalizeForSearch(
          '${ch.title} ${t.chapterTitle(ch)} ${h.title ?? ''} ${h.text} ${h.note ?? ''} ${h.tags.map(t.noteTagLabel).join(' ')}',
        );
        if (!hay.contains(normQ)) return false;
      }
      return true;
    }).toList();

    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    final hasActiveFilter = _kindFilter != _NoteKindFilter.all ||
        _colorFilter != null ||
        _tagFilter != null ||
        normQ.isNotEmpty;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
          child: TextField(
            controller: _notesSearchController,
            onChanged: (v) => setState(() => _notesQuery = v),
            style: TextStyle(
              fontFamily: AppTypography.uiFont,
              fontSize: 13.5,
              color: p.ink,
            ),
            decoration: InputDecoration(
              isDense: true,
              hintText: t.searchNotesHint,
              prefixIcon: Icon(
                Icons.search_rounded,
                size: 18,
                color: p.inkMuted,
              ),
              suffixIcon: _notesQuery.isNotEmpty
                  ? IconButton(
                      tooltip: t.clear,
                      icon: Icon(
                        Icons.close_rounded,
                        size: 16,
                        color: p.inkMuted,
                      ),
                      onPressed: () {
                        _notesSearchController.clear();
                        setState(() => _notesQuery = '');
                      },
                    )
                  : null,
              filled: true,
              fillColor: p.surface,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 10,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: p.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: p.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: p.accent),
              ),
            ),
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(16, 2, 16, 10),
          child: Row(
            children: [
              _filterChip(
                p: p,
                label: t.filterAll,
                selected: _kindFilter == _NoteKindFilter.all &&
                    _colorFilter == null &&
                    _tagFilter == null,
                onTap: () => setState(() {
                  _kindFilter = _NoteKindFilter.all;
                  _colorFilter = null;
                  _tagFilter = null;
                }),
              ),
              const SizedBox(width: 6),
              _filterChip(
                p: p,
                label: t.filterHighlightsOnly,
                selected: _kindFilter == _NoteKindFilter.highlights,
                onTap: () => setState(() {
                  _kindFilter = _kindFilter == _NoteKindFilter.highlights
                      ? _NoteKindFilter.all
                      : _NoteKindFilter.highlights;
                }),
              ),
              const SizedBox(width: 6),
              _filterChip(
                p: p,
                label: t.filterNotesOnly,
                selected: _kindFilter == _NoteKindFilter.notes,
                onTap: () => setState(() {
                  _kindFilter = _kindFilter == _NoteKindFilter.notes
                      ? _NoteKindFilter.all
                      : _NoteKindFilter.notes;
                }),
              ),
              const SizedBox(width: 10),
              for (final token in kHighlightColorTokens) ...[
                _colorDotChip(
                  p: p,
                  swatch: p.highlightSwatchFor(token),
                  tooltip: t.colorLabel(token),
                  selected: _colorFilter == token,
                  onTap: () => setState(() {
                    _colorFilter = _colorFilter == token ? null : token;
                  }),
                ),
                const SizedBox(width: 6),
              ],
              const SizedBox(width: 4),
              for (final tag in kNoteTags) ...[
                _filterChip(
                  p: p,
                  label: t.noteTagLabel(tag),
                  selected: _tagFilter == tag,
                  onTap: () => setState(() {
                    _tagFilter = _tagFilter == tag ? null : tag;
                  }),
                ),
                const SizedBox(width: 6),
              ],
            ],
          ),
        ),
        Expanded(
          child: filtered.isEmpty
              ? AgyEmptyState(
                  icon: Icons.filter_list_off_rounded,
                  title: t.noResultsTitle,
                  message: t.noMatchingNotesBody,
                  actionLabel: hasActiveFilter ? t.clear : null,
                  onAction: hasActiveFilter
                      ? () {
                          _notesSearchController.clear();
                          setState(() {
                            _notesQuery = '';
                            _kindFilter = _NoteKindFilter.all;
                            _colorFilter = null;
                            _tagFilter = null;
                          });
                        }
                      : null,
                )
              : Scrollbar(
                  child: ListView(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: EdgeInsets.fromLTRB(16, 4, 16, bottomInset + 24),
                    children: [
                      AgyGroupedCard(
                        color: p.surface,
                        children: filtered.map((h) {
                          final ch = chapters[h.chapterIndex];
                          final swatch = p.highlightSwatchFor(h.colorToken);
                          return InkWell(
                            onTap: () => widget.onOpenChapter(
                              ch.index,
                              targetHighlightId: h.id,
                              targetParagraphIndex:
                                  h.isStandalone ? null : h.paragraphIndex,
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Row(
                                    children: [
                                      AgyStatusDot(color: swatch, size: 7.5),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          t.chapterTitle(ch),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          textDirection: t.lang.textDirection,
                                          textAlign:
                                              Directionality.of(context) ==
                                                      TextDirection.ltr
                                                  ? TextAlign.left
                                                  : TextAlign.right,
                                          style: TextStyle(
                                            fontFamily: AppTypography.uiFont,
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w600,
                                            color: p.ink,
                                          ),
                                        ),
                                      ),
                                      IconButton(
                                        visualDensity: VisualDensity.compact,
                                        tooltip: t.editLabel,
                                        icon: Icon(
                                          Icons.edit_outlined,
                                          size: 16,
                                          color: p.inkMuted,
                                        ),
                                        onPressed: () => _editEntry(h, ch, t),
                                      ),
                                      if (!h.isStandalone && h.text.isNotEmpty)
                                        IconButton(
                                          visualDensity: VisualDensity.compact,
                                          tooltip: t.copyWithCitation,
                                          icon: Icon(
                                            Icons.copy_rounded,
                                            size: 15.5,
                                            color: p.inkMuted,
                                          ),
                                          onPressed: () {
                                            Clipboard.setData(
                                              ClipboardData(
                                                text: ArabicTextUtils
                                                    .formatCitation(
                                                  quote: h.text,
                                                  chapterTitle: ch.title,
                                                ),
                                              ),
                                            );
                                            ScaffoldMessenger.of(context)
                                                .showSnackBar(
                                              SnackBar(
                                                content:
                                                    Text(t.copiedWithCitation),
                                              ),
                                            );
                                          },
                                        ),
                                      IconButton(
                                        visualDensity: VisualDensity.compact,
                                        tooltip: t.delete,
                                        icon: Icon(
                                          Icons.delete_outline_rounded,
                                          size: 16.5,
                                          color: p.inkSubtle,
                                        ),
                                        onPressed: () => _deleteWithUndo(h, t),
                                      ),
                                    ],
                                  ),
                                  if (h.isStandalone) ...[
                                    const SizedBox(height: 6),
                                    Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 7,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color:
                                                swatch.withValues(alpha: 0.14),
                                            borderRadius:
                                                BorderRadius.circular(6),
                                          ),
                                          child: Text(
                                            t.standaloneNoteLabel,
                                            style: TextStyle(
                                              fontFamily: AppTypography.uiFont,
                                              fontSize: 10.5,
                                              fontWeight: FontWeight.w600,
                                              color: swatch,
                                            ),
                                          ),
                                        ),
                                        if (h.title != null &&
                                            h.title!.isNotEmpty) ...[
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              h.title!,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontFamily:
                                                    AppTypography.uiFont,
                                                fontSize: 13.5,
                                                fontWeight: FontWeight.w600,
                                                color: p.ink,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ] else if (h.text.isNotEmpty) ...[
                                    const SizedBox(height: 8),
                                    Container(
                                      padding:
                                          const EdgeInsetsDirectional.fromSTEB(
                                              10, 6, 10, 6),
                                      decoration: BoxDecoration(
                                        color:
                                            p.highlightColorFor(h.colorToken),
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border(
                                          right: BorderSide(
                                            color: swatch,
                                            width: 2.2,
                                          ),
                                        ),
                                      ),
                                      child: Text(
                                        h.text,
                                        maxLines: 4,
                                        overflow: TextOverflow.ellipsis,
                                        textDirection: TextDirection.rtl,
                                        style: TextStyle(
                                          fontFamily:
                                              AppTypography.classicReadingFont,
                                          fontSize: 15,
                                          color: p.readingInk,
                                          height: 1.65,
                                        ),
                                      ),
                                    ),
                                  ],
                                  if (h.hasNote) ...[
                                    const SizedBox(height: 8),
                                    Text(
                                      h.note!,
                                      style: TextStyle(
                                        fontFamily: AppTypography.uiFont,
                                        fontSize: 13,
                                        color: p.ink,
                                        height: 1.5,
                                      ),
                                    ),
                                  ],
                                  if (h.tags.isNotEmpty) ...[
                                    const SizedBox(height: 8),
                                    Wrap(
                                      spacing: 5,
                                      runSpacing: 4,
                                      children: h.tags.map((tag) {
                                        return Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: p.surfaceElevated,
                                            borderRadius:
                                                BorderRadius.circular(999),
                                            border: Border.all(
                                              color: p.border,
                                              width: 0.75,
                                            ),
                                          ),
                                          child: Text(
                                            t.noteTagLabel(tag),
                                            style: TextStyle(
                                              fontFamily: AppTypography.uiFont,
                                              fontSize: 10.5,
                                              color: p.inkMuted,
                                            ),
                                          ),
                                        );
                                      }).toList(),
                                    ),
                                  ],
                                  const SizedBox(height: 6),
                                  Row(
                                    children: [
                                      Text(
                                        t.formatRelativeDate(
                                          h.updatedAt ?? h.createdAt,
                                          useArabicIndic: useAr,
                                        ),
                                        style: TextStyle(
                                          fontFamily: AppTypography.uiFont,
                                          fontSize: 11,
                                          color: p.inkSubtle,
                                        ),
                                      ),
                                      const Spacer(),
                                      Text(
                                        t.jumpToPassage,
                                        style: TextStyle(
                                          fontFamily: AppTypography.uiFont,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w500,
                                          color: p.accent,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
        ),
      ],
    );
  }

  Widget _filterChip({
    required AgyPalette p,
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Material(
      color: selected ? p.accentSoft : p.surface,
      shape: StadiumBorder(
        side: BorderSide(color: selected ? p.accent : p.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
          child: Text(
            label,
            style: TextStyle(
              fontFamily: AppTypography.uiFont,
              fontSize: 12,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              color: selected ? p.accent : p.inkMuted,
            ),
          ),
        ),
      ),
    );
  }

  Widget _colorDotChip({
    required AgyPalette p,
    required Color swatch,
    required String tooltip,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: selected ? p.surfacePressed : p.surface,
        shape: CircleBorder(
          side: BorderSide(
              color: selected ? swatch : p.border, width: selected ? 1.5 : 1),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(7),
            child: Container(
              width: 11,
              height: 11,
              decoration: BoxDecoration(
                color: swatch,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _editEntry(HighlightEntry h, BookChapter ch, AppStrings t) {
    showAnnotationSheet(
      context: context,
      chapter: ch,
      isStandalone: h.isStandalone,
      quoteText: h.text,
      existing: h,
      onSave: ({
        required String colorToken,
        String? title,
        String? note,
        required List<String> tags,
      }) {
        ref.read(highlightsProvider.notifier).saveHighlight(
              id: h.id,
              chapterIndex: h.chapterIndex,
              paragraphIndex: h.paragraphIndex,
              startOffset: h.startOffset,
              endOffset: h.endOffset,
              text: h.text,
              colorToken: colorToken,
              title: title,
              note: note,
              tags: tags,
              isStandalone: h.isStandalone,
            );
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(t.noteSaved)),
        );
      },
      onDelete: () => _deleteWithUndo(h, t),
    );
  }

  void _deleteWithUndo(HighlightEntry h, AppStrings t) {
    final items = ref.read(highlightsProvider);
    final idx = items.indexWhere((e) => e.id == h.id);
    ref.read(highlightsProvider.notifier).deleteById(h.id);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(t.highlightRemoved),
        action: SnackBarAction(
          label: t.undo,
          onPressed: () => ref
              .read(highlightsProvider.notifier)
              .restoreEntry(h, atIndex: idx < 0 ? 0 : idx),
        ),
      ),
    );
  }

  Future<void> _openNewNotePicker(
    List<BookChapter> chapters,
    AppStrings t,
  ) async {
    if (chapters.isEmpty) return;
    final lastIdx = ref
        .read(readingProgressProvider)
        .lastChapterIndex
        .clamp(0, chapters.length - 1);
    final targetChapter = chapters[lastIdx];
    await showAnnotationSheet(
      context: context,
      chapter: targetChapter,
      isStandalone: true,
      onSave: ({
        required String colorToken,
        String? title,
        String? note,
        required List<String> tags,
      }) {
        ref.read(highlightsProvider.notifier).saveHighlight(
              chapterIndex: targetChapter.index,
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
  }

  Future<void> _handleNotesMenu(
    String action,
    List<BookChapter> chapters,
    AppStrings t,
  ) async {
    final notifier = ref.read(highlightsProvider.notifier);
    if (action == 'md') {
      final md = notifier.exportAsMarkdown(chapters, t);
      await Clipboard.setData(ClipboardData(text: md));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(t.copiedExport)),
      );
    } else if (action == 'json') {
      final raw = notifier.exportAsJson();
      await Clipboard.setData(ClipboardData(text: raw));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(t.copiedExport)),
      );
    } else if (action == 'import') {
      _showImportDialog(t);
    }
  }

  Future<void> _showImportDialog(AppStrings t) async {
    final controller = TextEditingController();
    final raw = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(t.importJsonLabel),
        content: TextField(
          controller: controller,
          maxLines: 6,
          minLines: 4,
          decoration: InputDecoration(
            hintText: t.importJsonHint,
            border: const OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(t.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(controller.text),
            child: Text(t.add),
          ),
        ],
      ),
    );
    controller.dispose();
    if (raw == null || raw.trim().isEmpty || !mounted) return;
    try {
      final count = ref.read(highlightsProvider.notifier).importFromJson(raw);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(t.importedCountMsg(count))),
      );
    } catch (_) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(t.invalidImportMsg)),
      );
    }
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
                    color: isDone ? p.dotGreen : p.inkMuted,
                    size: 6.5,
                  ),
                  title: Text(
                    t.chapterTitle(ch),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textDirection: t.lang.textDirection,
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
