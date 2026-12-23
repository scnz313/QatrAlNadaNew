import 'package:flutter/material.dart';

import '../../../core/design/app_colors.dart';
import '../../../core/design/app_spacing.dart';
import '../../../core/design/app_typography.dart';
import '../../../core/utils/arabic_text_utils.dart';
import '../../../core/widgets/arabic_card.dart';
import '../../../core/widgets/islamic_ornaments.dart';
import '../../../data/book_catalog.dart';
import '../../../data/models/book_models.dart';

/// Footer at the end of every chapter offering completion toggle, prev/next cards,
/// and quick jumps to sibling sections within the same authentic major Part.
class RelatedSectionsCard extends StatelessWidget {
  final BookChapter currentChapter;
  final List<BookChapter> allChapters;
  final bool isCompleted;
  final bool useArabicDigits;
  final VoidCallback onToggleCompleted;
  final ValueChanged<int> onNavigateChapter;

  const RelatedSectionsCard({
    super.key,
    required this.currentChapter,
    required this.allChapters,
    required this.isCompleted,
    required this.useArabicDigits,
    required this.onToggleCompleted,
    required this.onNavigateChapter,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final idx = currentChapter.index;
    final prevChapter = idx > 0 ? allChapters[idx - 1] : null;
    final nextChapter =
        idx < allChapters.length - 1 ? allChapters[idx + 1] : null;
    final part = BookCatalog.partForChapterId(currentChapter.id);
    final siblings = allChapters
        .where(
          (c) =>
              c.meta.partNumber == part.number &&
              c.index != currentChapter.index,
        )
        .take(5)
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const OrnamentalRule(padding: EdgeInsets.symmetric(vertical: 20)),

        // Mark as read toggle
        Center(
          child: OutlinedButton.icon(
            onPressed: onToggleCompleted,
            style: OutlinedButton.styleFrom(
              backgroundColor: isCompleted ? p.dewWash : Colors.transparent,
              foregroundColor: p.dewInk,
              side: BorderSide(
                color: isCompleted ? p.dewInk : p.hairline,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 11),
            ),
            icon: Icon(
              isCompleted
                  ? Icons.check_circle_rounded
                  : Icons.check_circle_outline_rounded,
              size: 19,
            ),
            label: Text(
              isCompleted ? 'أُنجزت قراءة هذا الفصل' : 'وضع علامة «تمّت القراءة»',
            ),
          ),
        ),
        const SizedBox(height: 22),

        // Previous / Next Chapter Cards (RTL native order: right=previous, left=next)
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: prevChapter != null
                  ? _NavCard(
                      label: 'الفصل السابق',
                      title: prevChapter.title,
                      icon: Icons.arrow_back_rounded,
                      alignStart: true,
                      onTap: () => onNavigateChapter(prevChapter.index),
                    )
                  : const SizedBox.shrink(),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: nextChapter != null
                  ? _NavCard(
                      label: 'الفصل التالي',
                      title: nextChapter.title,
                      icon: Icons.arrow_forward_rounded,
                      alignStart: false,
                      isPrimary: true,
                      onTap: () => onNavigateChapter(nextChapter.index),
                    )
                  : const SizedBox.shrink(),
            ),
          ],
        ),

        if (siblings.isNotEmpty) ...[
          const SizedBox(height: 24),
          Text(
            'فصول متصلة ضمن «${part.title}»',
            style: TextStyle(
              fontFamily: AppTypography.uiFont,
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: p.inkMuted,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: siblings.map((s) {
              return ActionChip(
                label: Text(
                  '${ArabicTextUtils.formatNumber(s.id, useArabicIndic: useArabicDigits)}. ${s.title}',
                  style: TextStyle(
                    fontFamily: AppTypography.uiFont,
                    fontSize: 12,
                    color: p.ink,
                  ),
                ),
                backgroundColor: p.surface,
                side: BorderSide(color: p.hairline),
                onPressed: () => onNavigateChapter(s.index),
              );
            }).toList(),
          ),
        ],
        const SizedBox(height: AppSpacing.xxxl),
      ],
    );
  }
}

class _NavCard extends StatelessWidget {
  final String label;
  final String title;
  final IconData icon;
  final bool alignStart;
  final bool isPrimary;
  final VoidCallback onTap;

  const _NavCard({
    required this.label,
    required this.title,
    required this.icon,
    required this.alignStart,
    this.isPrimary = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return ArabicCard(
      padding: const EdgeInsets.all(14),
      color: isPrimary ? p.dewWash.withValues(alpha: 0.55) : p.surface,
      borderColor: isPrimary ? p.dewInk.withValues(alpha: 0.35) : p.hairline,
      onTap: onTap,
      child: Column(
        crossAxisAlignment:
            alignStart ? CrossAxisAlignment.start : CrossAxisAlignment.end,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (alignStart) ...[
                Icon(icon, size: 15, color: isPrimary ? p.dewInk : p.inkMuted),
                const SizedBox(width: 4),
              ],
              Text(
                label,
                style: TextStyle(
                  fontFamily: AppTypography.uiFont,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: isPrimary ? p.dewInk : p.inkSubtle,
                ),
              ),
              if (!alignStart) ...[
                const SizedBox(width: 4),
                Icon(icon, size: 15, color: isPrimary ? p.dewInk : p.inkMuted),
              ],
            ],
          ),
          const SizedBox(height: 6),
          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: alignStart ? TextAlign.right : TextAlign.left,
            style: TextStyle(
              fontFamily: AppTypography.classicReadingFont,
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: p.ink,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}
