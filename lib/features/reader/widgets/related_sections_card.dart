import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design/app_colors.dart';
import '../../../core/design/app_typography.dart';
import '../../../data/models/book_models.dart';
import '../../../state/providers.dart';

/// Minimal open-canvas chapter footer — clean hairlines and calm monochrome
/// controls without bordered boxes or loud accent colors.
class RelatedSectionsCard extends ConsumerWidget {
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
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final t = ref.watch(appStringsProvider);
    final idx = currentChapter.index;
    final prevChapter = idx > 0 ? allChapters[idx - 1] : null;
    final nextChapter =
        idx < allChapters.length - 1 ? allChapters[idx + 1] : null;

    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Divider(color: p.divider, height: 1, thickness: 0.75),
          const SizedBox(height: 6),
          _FooterActionRow(
            icon: isCompleted
                ? Icons.check_circle_rounded
                : Icons.check_circle_outline_rounded,
            iconColor: isCompleted ? p.ink : p.inkSubtle,
            label: isCompleted ? t.chapterCompleted : t.markCompleted,
            labelColor: isCompleted ? p.ink : p.inkMuted,
            onTap: onToggleCompleted,
          ),
          if (nextChapter != null) ...[
            Divider(color: p.divider, height: 1, thickness: 0.6),
            _FooterChapterRow(
              caption: t.nextLabel,
              chapterTitle: nextChapter.title,
              icon: Icons.arrow_forward_rounded,
              iconColor: p.ink,
              titleColor: p.ink,
              onTap: () => onNavigateChapter(nextChapter.index),
            ),
          ],
          if (prevChapter != null) ...[
            Divider(color: p.divider, height: 1, thickness: 0.6),
            _FooterChapterRow(
              caption: t.prevLabel,
              chapterTitle: prevChapter.title,
              icon: Icons.arrow_back_rounded,
              iconColor: p.inkSubtle,
              titleColor: p.inkMuted,
              onTap: () => onNavigateChapter(prevChapter.index),
            ),
          ],
        ],
      ),
    );
  }
}

class _FooterActionRow extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final Color labelColor;
  final VoidCallback onTap;

  const _FooterActionRow({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.labelColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 13),
        child: Row(
          children: [
            Icon(icon, size: 17, color: iconColor),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontFamily: AppTypography.uiFont,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w500,
                  color: labelColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FooterChapterRow extends StatelessWidget {
  final String caption;
  final String chapterTitle;
  final IconData icon;
  final Color iconColor;
  final Color titleColor;
  final VoidCallback onTap;

  const _FooterChapterRow({
    required this.caption,
    required this.chapterTitle,
    required this.icon,
    required this.iconColor,
    required this.titleColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final align = Directionality.of(context) == TextDirection.ltr
        ? TextAlign.left
        : TextAlign.right;

    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
        child: Row(
          children: [
            Icon(icon, size: 17, color: iconColor),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    caption,
                    style: TextStyle(
                      fontFamily: AppTypography.uiFont,
                      fontSize: 11,
                      color: p.inkSubtle,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    chapterTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textDirection: TextDirection.rtl,
                    textAlign: align,
                    style: TextStyle(
                      fontFamily: AppTypography.uiFont,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: titleColor,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
