import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design/app_colors.dart';
import '../../../core/design/app_typography.dart';
import '../../../core/utils/arabic_text_utils.dart';
import '../../../core/widgets/agy_primitives.dart';
import '../../../data/models/book_models.dart';
import '../../../state/providers.dart';

/// Unified modal bottom sheet for:
/// 1. Creating/editing an exact-span highlight (with optional note, color & tags).
/// 2. Editing a legacy whole-paragraph highlight.
/// 3. Creating/editing a standalone chapter note (with optional title, body & tags).
Future<void> showAnnotationSheet({
  required BuildContext context,
  required BookChapter chapter,
  required bool isStandalone,
  String quoteText = '',
  HighlightEntry? existing,
  required void Function({
    required String colorToken,
    String? title,
    String? note,
    required List<String> tags,
  }) onSave,
  VoidCallback? onDelete,
}) {
  FocusManager.instance.primaryFocus?.unfocus();
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: false,
    backgroundColor: context.palette.surface,
    builder: (ctx) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom),
      child: _AnnotationSheet(
        chapter: chapter,
        isStandalone: isStandalone,
        quoteText: quoteText,
        existing: existing,
        onSave: onSave,
        onDelete: onDelete,
      ),
    ),
  );
}

class _AnnotationSheet extends ConsumerStatefulWidget {
  final BookChapter chapter;
  final bool isStandalone;
  final String quoteText;
  final HighlightEntry? existing;
  final void Function({
    required String colorToken,
    String? title,
    String? note,
    required List<String> tags,
  }) onSave;
  final VoidCallback? onDelete;

  const _AnnotationSheet({
    required this.chapter,
    required this.isStandalone,
    required this.quoteText,
    required this.existing,
    required this.onSave,
    required this.onDelete,
  });

  @override
  ConsumerState<_AnnotationSheet> createState() => _AnnotationSheetState();
}

class _AnnotationSheetState extends ConsumerState<_AnnotationSheet> {
  late String _selectedColor;
  late final Set<String> _selectedTags;
  late final TextEditingController _titleController;
  late final TextEditingController _noteController;
  String? _validationError;

  @override
  void initState() {
    super.initState();
    final existingColor = widget.existing?.colorToken ?? 'amber';
    // Normalize legacy tokens to their v2 equivalents.
    _selectedColor = switch (existingColor) {
      'sage' => 'green',
      'rose' => 'red',
      _ =>
        kHighlightColorTokens.contains(existingColor) ? existingColor : 'amber',
    };
    _selectedTags = Set<String>.from(widget.existing?.tags ?? const []);
    _titleController =
        TextEditingController(text: widget.existing?.title ?? '');
    _noteController = TextEditingController(text: widget.existing?.note ?? '');
  }

  @override
  void dispose() {
    _titleController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final t = ref.watch(appStringsProvider);
    final isEdit = widget.existing != null;
    final sheetTitle = widget.isStandalone
        ? (isEdit ? t.editChapterNoteTitle : t.addChapterNoteTitle)
        : (isEdit ? t.editNoteTitle : t.addHighlightTitle);
    final displayedQuote = widget.quoteText.isNotEmpty
        ? widget.quoteText
        : (widget.existing?.text ?? '');

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        16,
        10,
        16,
        MediaQuery.viewPaddingOf(context).bottom + 20,
      ),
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
          const SizedBox(height: 12),
          Row(
            children: [
              AgyCircleButton(
                icon: Icons.close_rounded,
                tooltip: t.close,
                size: 34,
                onPressed: () => Navigator.of(context).pop(),
              ),
              Expanded(
                child: Text(
                  sheetTitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: AppTypography.uiFont,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: p.ink,
                  ),
                ),
              ),
              if (!widget.isStandalone && displayedQuote.isNotEmpty)
                AgyCircleButton(
                  icon: Icons.copy_rounded,
                  tooltip: t.copyWithCitation,
                  size: 34,
                  onPressed: () {
                    final citation = ArabicTextUtils.formatCitation(
                      quote: displayedQuote,
                      chapterTitle: widget.chapter.title,
                    );
                    Clipboard.setData(ClipboardData(text: citation));
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(t.copiedWithCitation)),
                    );
                  },
                )
              else
                const SizedBox(width: 34),
            ],
          ),
          const SizedBox(height: 14),
          if (!widget.isStandalone && displayedQuote.isNotEmpty) ...[
            Text(
              t.selectedQuoteLabel,
              style: TextStyle(
                fontFamily: AppTypography.uiFont,
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: p.inkSubtle,
              ),
            ),
            const SizedBox(height: 6),
            Container(
              constraints: const BoxConstraints(maxHeight: 140),
              decoration: BoxDecoration(
                color: p.highlightColorFor(_selectedColor),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: p
                      .highlightSwatchFor(_selectedColor)
                      .withValues(alpha: 0.4),
                ),
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(12),
                child: Text(
                  displayedQuote,
                  textDirection: TextDirection.rtl,
                  style: TextStyle(
                    fontFamily: AppTypography.classicReadingFont,
                    fontSize: 16,
                    color: p.ink,
                    height: 1.75,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
          ],
          if (widget.isStandalone) ...[
            TextField(
              controller: _titleController,
              textInputAction: TextInputAction.next,
              style: TextStyle(
                fontFamily: AppTypography.uiFont,
                fontSize: 14.5,
                fontWeight: FontWeight.w600,
                color: p.ink,
              ),
              decoration: _inputDecoration(p, t.noteTitleHint),
            ),
            const SizedBox(height: 10),
          ],
          // 5 muted Antigravity highlight color dots
          Row(
            children: kHighlightColorTokens.map((token) {
              final selected = _selectedColor == token;
              final swatch = p.highlightSwatchFor(token);
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: Material(
                    color: selected ? p.surfacePressed : p.surfaceElevated,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(
                        color: selected ? swatch : p.border,
                        width: selected ? 1.5 : 1,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => setState(() => _selectedColor = token),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 14,
                              height: 14,
                              decoration: BoxDecoration(
                                color: swatch,
                                shape: BoxShape.circle,
                                border: selected
                                    ? Border.all(color: p.ink, width: 1.5)
                                    : null,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              t.colorLabel(token),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: AppTypography.uiFont,
                                fontSize: 10.5,
                                fontWeight: selected
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                                color: selected ? p.ink : p.inkMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 14),
          Text(
            t.tagsLabel,
            style: TextStyle(
              fontFamily: AppTypography.uiFont,
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: p.inkSubtle,
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: kNoteTags.map((tag) {
              final active = _selectedTags.contains(tag);
              return Material(
                color: active ? p.accentSoft : p.surfaceElevated,
                shape: StadiumBorder(
                  side: BorderSide(
                    color: active ? p.accent : p.border,
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () {
                    setState(() {
                      if (active) {
                        _selectedTags.remove(tag);
                      } else {
                        _selectedTags.add(tag);
                      }
                    });
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 6,
                    ),
                    child: Text(
                      t.noteTagLabel(tag),
                      style: TextStyle(
                        fontFamily: AppTypography.uiFont,
                        fontSize: 12,
                        fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                        color: active ? p.accent : p.inkMuted,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _noteController,
            maxLines: 5,
            minLines: 2,
            onChanged: (_) {
              if (_validationError != null) {
                setState(() => _validationError = null);
              }
            },
            style: TextStyle(
              fontFamily: AppTypography.uiFont,
              fontSize: 14,
              color: p.ink,
              height: 1.5,
            ),
            decoration: _inputDecoration(
              p,
              widget.isStandalone ? t.standaloneNoteHint : t.noteHint,
              errorText: _validationError,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              if (widget.onDelete != null) ...[
                OutlinedButton(
                  onPressed: () {
                    widget.onDelete!.call();
                    Navigator.of(context).pop();
                  },
                  child: Text(t.delete),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: FilledButton(
                  onPressed: () {
                    final noteText = _noteController.text.trim();
                    if (widget.isStandalone && noteText.isEmpty) {
                      setState(() => _validationError = t.noteRequired);
                      return;
                    }
                    widget.onSave(
                      colorToken: _selectedColor,
                      title: widget.isStandalone ? _titleController.text : null,
                      note: _noteController.text,
                      tags: _selectedTags.toList()..sort(),
                    );
                    Navigator.of(context).pop();
                  },
                  child: Text(isEdit ? t.save : t.add),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  InputDecoration _inputDecoration(
    AgyPalette p,
    String hint, {
    String? errorText,
  }) {
    return InputDecoration(
      hintText: hint,
      errorText: errorText,
      filled: true,
      fillColor: p.surfaceElevated,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: p.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: p.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: p.accent),
      ),
    );
  }
}
