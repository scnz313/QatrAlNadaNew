import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/design/app_colors.dart';
import '../../../core/design/app_spacing.dart';
import '../../../core/design/app_typography.dart';
import '../../../core/utils/arabic_text_utils.dart';
import '../../../data/models/book_models.dart';

/// Opens a refined sheet to highlight a paragraph, attach a personal grammatical note,
/// copy with classical citation, or remove an existing highlight.
Future<void> showParagraphActionSheet({
  required BuildContext context,
  required BookChapter chapter,
  required int paragraphIndex,
  required String paragraphText,
  HighlightEntry? existing,
  required void Function(String colorToken, String? note) onSave,
  required VoidCallback? onDelete,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (ctx) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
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

class _ParagraphActionSheet extends StatefulWidget {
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
  State<_ParagraphActionSheet> createState() => _ParagraphActionSheetState();
}

class _ParagraphActionSheetState extends State<_ParagraphActionSheet> {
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
    final preview = widget.paragraphText.length > 130
        ? '${widget.paragraphText.substring(0, 130)}…'
        : widget.paragraphText;

    const swatches = [
      ('amber', 'عنبري'),
      ('sage', 'زمردي'),
      ('rose', 'عقيقي'),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        12,
        AppSpacing.lg,
        AppSpacing.xl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 42,
              height: 4.5,
              decoration: BoxDecoration(
                color: p.hairline,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Text(
                  widget.existing != null
                      ? 'تعديل التظليل والحاشية'
                      : 'تظليل الفقرة وإضافة حاشية',
                  style: TextStyle(
                    fontFamily: AppTypography.uiFont,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: p.ink,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'نسخ مع الإحالة',
                onPressed: () {
                  final citation = ArabicTextUtils.formatCitation(
                    quote: widget.paragraphText,
                    chapterTitle: widget.chapter.title,
                  );
                  Clipboard.setData(ClipboardData(text: citation));
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('تم نسخ النص مع الإحالة')),
                  );
                },
                icon: Icon(Icons.copy_rounded, color: p.dewInk, size: 20),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: p.highlightColorFor(_selectedColor),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: p.hairline),
            ),
            child: Text(
              preview,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: AppTypography.classicReadingFont,
                fontSize: 15.5,
                color: p.ink,
                height: 1.7,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'لون الحبر المميِّز',
            style: TextStyle(
              fontFamily: AppTypography.uiFont,
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: p.inkMuted,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: swatches.map((entry) {
              final token = entry.$1;
              final label = entry.$2;
              final selected = _selectedColor == token;
              final swatchColor = p.highlightSwatchFor(token);
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () => setState(() => _selectedColor = token),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: selected
                            ? swatchColor.withValues(alpha: 0.16)
                            : p.canvas,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: selected ? swatchColor : p.hairline,
                          width: selected ? 1.8 : 1,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 14,
                            height: 14,
                            decoration: BoxDecoration(
                              color: swatchColor,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 7),
                          Text(
                            label,
                            style: TextStyle(
                              fontFamily: AppTypography.uiFont,
                              fontSize: 13,
                              fontWeight: selected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: p.ink,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _noteController,
            maxLines: 3,
            minLines: 2,
            decoration: const InputDecoration(
              labelText: 'حاشيتك أو فائدتك النحوية (اختياري)',
              hintText: 'اكتب تعليقاً أو إعراباً أو شاهداً مرتبطاً...',
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              if (widget.onDelete != null) ...[
                OutlinedButton.icon(
                  onPressed: () {
                    widget.onDelete!.call();
                    Navigator.of(context).pop();
                  },
                  icon: const Icon(Icons.delete_outline_rounded, size: 18),
                  label: const Text('حذف'),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: FilledButton.icon(
                  onPressed: () {
                    widget.onSave(_selectedColor, _noteController.text);
                    Navigator.of(context).pop();
                  },
                  icon: const Icon(Icons.bookmark_added_outlined, size: 18),
                  label: Text(widget.existing != null ? 'حفظ التعديل' : 'حفظ'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
