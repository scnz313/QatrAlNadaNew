import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design/app_colors.dart';
import '../../../core/design/app_typography.dart';
import '../../../core/utils/arabic_text_utils.dart';
import '../../../core/widgets/agy_primitives.dart';
import '../../../data/models/book_models.dart';
import '../../../state/providers.dart';

Future<void> showParagraphActionSheet({
  required BuildContext context,
  required BookChapter chapter,
  required int paragraphIndex,
  required String paragraphText,
  HighlightEntry? existing,
  required void Function(String colorToken, String? note) onSave,
  required VoidCallback? onDelete,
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
      child: _ParagraphActionSheet(
        chapter: chapter,
        paragraphIndex: paragraphIndex,
        paragraphText: paragraphText,
        existing: existing,
        onSave: onSave,
        onDelete: onDelete,
      ),
    ),
  );
}

class _ParagraphActionSheet extends ConsumerStatefulWidget {
  final BookChapter chapter;
  final int paragraphIndex;
  final String paragraphText;
  final HighlightEntry? existing;
  final void Function(String colorToken, String? note) onSave;
  final VoidCallback? onDelete;

  const _ParagraphActionSheet({
    required this.chapter,
    required this.paragraphIndex,
    required this.paragraphText,
    required this.existing,
    required this.onSave,
    required this.onDelete,
  });

  @override
  ConsumerState<_ParagraphActionSheet> createState() =>
      _ParagraphActionSheetState();
}

class _ParagraphActionSheetState extends ConsumerState<_ParagraphActionSheet> {
  late String _selectedColor;
  late final TextEditingController _noteController;

  @override
  void initState() {
    super.initState();
    _selectedColor = widget.existing?.colorToken ?? 'amber';
    _noteController = TextEditingController(text: widget.existing?.note ?? '');
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final t = ref.watch(appStringsProvider);
    final preview = widget.paragraphText.length > 120
        ? '${widget.paragraphText.substring(0, 120)}…'
        : widget.paragraphText;

    const tokens = ['amber', 'blue', 'green'];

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
                  widget.existing != null
                      ? t.editNoteTitle
                      : t.addHighlightTitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: AppTypography.uiFont,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: p.ink,
                  ),
                ),
              ),
              AgyCircleButton(
                icon: Icons.copy_rounded,
                tooltip: t.copyWithCitation,
                size: 34,
                onPressed: () {
                  final citation = ArabicTextUtils.formatCitation(
                    quote: widget.paragraphText,
                    chapterTitle: widget.chapter.title,
                  );
                  Clipboard.setData(ClipboardData(text: citation));
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(t.copiedWithCitation)),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: p.highlightColorFor(_selectedColor),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: p.border),
            ),
            child: Text(
              preview,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              textDirection: TextDirection.rtl,
              style: TextStyle(
                fontFamily: AppTypography.classicReadingFont,
                fontSize: 15.5,
                color: p.ink,
                height: 1.7,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: tokens.map((token) {
              final selected = _selectedColor == token;
              final swatch = p.highlightSwatchFor(token);
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Material(
                    color: selected ? p.surfacePressed : p.surfaceElevated,
                    shape: StadiumBorder(
                      side: BorderSide(
                        color: selected ? swatch : p.border,
                        width: selected ? 1.4 : 1,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => setState(() => _selectedColor = token),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 9),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            AgyStatusDot(color: swatch, size: 8),
                            const SizedBox(width: 7),
                            Text(
                              t.colorLabel(token),
                              style: TextStyle(
                                fontFamily: AppTypography.uiFont,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w500,
                                color: p.ink,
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
          TextField(
            controller: _noteController,
            maxLines: 3,
            minLines: 2,
            style: TextStyle(
              fontFamily: AppTypography.uiFont,
              fontSize: 14,
              color: p.ink,
            ),
            decoration: InputDecoration(
              hintText: t.noteHint,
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
                    widget.onSave(_selectedColor, _noteController.text);
                    Navigator.of(context).pop();
                  },
                  child: Text(widget.existing != null ? t.save : t.add),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
