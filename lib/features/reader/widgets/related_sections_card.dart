import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design/app_colors.dart';
import '../../../core/design/app_typography.dart';
import '../../../core/widgets/agy_primitives.dart';
import '../../../data/models/book_models.dart';
import '../../../state/providers.dart';

/// Clean grouped footer at the end of a chapter (`dashboard.jpg` / `devices.jpg` flat rows).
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
      padding: const EdgeInsets.only(top: 28, bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Divider(color: p.divider, height: 1),
          const SizedBox(height: 18),
          AgyGroupedCard(
            color: p.surface,
            children: [
              ListTile(
                dense: true,
                leading: Icon(
                  isCompleted
                      ? Icons.check_circle_rounded
                      : Icons.check_circle_outline_rounded,
                  size: 19,
                  color: isCompleted ? p.dotGreen : p.inkMuted,
                ),
                title: Text(
                  isCompleted ? t.chapterCompleted : t.markCompleted,
                  style: TextStyle(
                    fontFamily: AppTypography.uiFont,
                    fontSize: 14,
                    color: p.ink,
                  ),
                ),
                onTap: onToggleCompleted,
              ),
              if (nextChapter != null)
                ListTile(
                  dense: true,
                  leading: Icon(
                    Icons.arrow_forward_rounded,
                    size: 18,
                    color: p.accent,
                  ),
                  title: Text(
                    '${t.nextLabel} · ${nextChapter.title}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: AppTypography.uiFont,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: p.ink,
                    ),
                  ),
                  onTap: () => onNavigateChapter(nextChapter.index),
                ),
              if (prevChapter != null)
                ListTile(
                  dense: true,
                  leading: Icon(
                    Icons.arrow_back_rounded,
                    size: 18,
                    color: p.inkMuted,
                  ),
                  title: Text(
                    '${t.prevLabel} · ${prevChapter.title}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: AppTypography.uiFont,
                      fontSize: 14,
                      color: p.inkMuted,
                    ),
                  ),
                  onTap: () => onNavigateChapter(prevChapter.index),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
