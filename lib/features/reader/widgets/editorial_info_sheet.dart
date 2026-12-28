import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design/app_colors.dart';
import '../../../core/design/app_typography.dart';
import '../../../core/widgets/agy_primitives.dart';
import '../../../state/providers.dart';

Future<void> showEditorialInfoSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: false,
    backgroundColor: context.palette.surface,
    builder: (_) => const _EditorialInfoSheet(),
  );
}

class _EditorialInfoSheet extends ConsumerWidget {
  const _EditorialInfoSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final t = ref.watch(appStringsProvider);

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        16,
        10,
        16,
        MediaQuery.viewPaddingOf(context).bottom + 24,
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
                  t.editorialMethod,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: AppTypography.uiFont,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: p.ink,
                  ),
                ),
              ),
              const SizedBox(width: 34),
            ],
          ),
          const SizedBox(height: 16),
          AgyGroupedCard(
            color: p.surfaceElevated,
            children: [
              _note(p, t.editorialSourceTitle, t.editorialSourceBody),
              _note(p, t.editorialMatnTitle, t.editorialMatnBody),
              _note(p, t.editorialFixesTitle, t.editorialFixesBody),
              _note(p, t.englishStudySection, t.attributionLexicon),
            ],
          ),
        ],
      ),
    );
  }
}

Widget _note(AgyPalette p, String title, String body) {
  return Padding(
    padding: const EdgeInsets.all(14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontFamily: AppTypography.uiFont,
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
            color: p.ink,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          body,
          style: TextStyle(
            fontFamily: AppTypography.uiFont,
            fontSize: 13,
            color: p.inkMuted,
            height: 1.6,
          ),
        ),
      ],
    ),
  );
}
