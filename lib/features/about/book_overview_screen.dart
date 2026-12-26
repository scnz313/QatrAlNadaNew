import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design/app_colors.dart';
import '../../core/design/app_typography.dart';
import '../../core/utils/arabic_text_utils.dart';
import '../../core/widgets/agy_primitives.dart';
import '../../state/providers.dart';

/// Clean, zero-slop Book Overview screen with bilingual Arabic/English support.
class BookOverviewScreen extends ConsumerWidget {
  final VoidCallback? onStartReading;

  const BookOverviewScreen({super.key, this.onStartReading});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final t = ref.watch(appStringsProvider);
    final useAr = ref.watch(readerSettingsProvider).useArabicNumerals;
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;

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
                  Text(
                    t.aboutBookAndAuthor,
                    style: TextStyle(
                      fontFamily: AppTypography.uiFont,
                      fontSize: 16.5,
                      fontWeight: FontWeight.w600,
                      color: p.ink,
                    ),
                  ),
                ],
              ),
            ),
            Divider(height: 0.75, color: p.divider),
            Expanded(
              child: Scrollbar(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(16, 20, 16, bottomInset + 32),
                  children: [
                    Row(
                      children: [
                        const QatrDropMark(size: 30),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                t.appTitle,
                                style: TextStyle(
                                  fontFamily: AppTypography.uiFont,
                                  fontSize: 19,
                                  fontWeight: FontWeight.w700,
                                  color: p.ink,
                                ),
                              ),
                              Text(
                                '${t.authorShort} · ${t.authorYears}',
                                style: TextStyle(
                                  fontFamily: AppTypography.uiFont,
                                  fontSize: 12.5,
                                  color: p.inkMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    if (onStartReading != null) ...[
                      const SizedBox(height: 16),
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: FilledButton(
                          onPressed: () => onStartReading!.call(),
                          child: Text(t.openBook),
                        ),
                      ),
                    ],
                    AgySectionLabel(t.overviewSectionBook),
                    AgyGroupedCard(
                      color: p.surface,
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(14),
                          child: Text(
                            t.overviewBookBody,
                            style: TextStyle(
                              fontFamily: AppTypography.uiFont,
                              fontSize: 14,
                              color: p.ink,
                              height: 1.75,
                            ),
                          ),
                        ),
                      ],
                    ),
                    AgySectionLabel(t.overviewCurriculumTitle),
                    AgyGroupedCard(
                      color: p.surface,
                      children: [
                        for (int i = 0;
                            i < t.overviewCurriculumSteps.length;
                            i++)
                          _StepRow(
                            number: ArabicTextUtils.formatNumber(
                              i + 1,
                              useArabicIndic: useAr,
                            ),
                            title: t.overviewCurriculumSteps[i],
                            current: i == 1,
                          ),
                      ],
                    ),
                    AgySectionLabel(t.overviewAuthorTitle),
                    AgyGroupedCard(
                      color: p.surface,
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(14),
                          child: Text(
                            t.overviewAuthorBody,
                            style: TextStyle(
                              fontFamily: AppTypography.uiFont,
                              fontSize: 14,
                              color: p.ink,
                              height: 1.75,
                            ),
                          ),
                        ),
                      ],
                    ),
                    AgySectionLabel(t.overviewCommentariesTitle),
                    AgyGroupedCard(
                      color: p.surface,
                      children: t.overviewCommentaries
                          .map((line) => _plainRow(p, line))
                          .toList(),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _plainRow(AgyPalette p, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      child: Text(
        text,
        style: TextStyle(
          fontFamily: AppTypography.uiFont,
          fontSize: 13.5,
          color: p.ink,
        ),
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  final String number;
  final String title;
  final bool current;

  const _StepRow({
    required this.number,
    required this.title,
    required this.current,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      child: Row(
        children: [
          Text(
            number,
            style: TextStyle(
              fontFamily: AppTypography.uiFont,
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: current ? p.accent : p.inkSubtle,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontFamily: AppTypography.uiFont,
                fontSize: 14,
                fontWeight: current ? FontWeight.w600 : FontWeight.w400,
                color: current ? p.ink : p.inkMuted,
              ),
            ),
          ),
          if (current) AgyStatusDot(color: p.accent, size: 6.5),
        ],
      ),
    );
  }
}
