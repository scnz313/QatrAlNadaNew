import 'package:flutter/material.dart';

import '../../../core/design/app_colors.dart';
import '../../../core/design/app_typography.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/utils/arabic_text_utils.dart';
import '../../../data/study_resources_repository.dart';

/// Quiet Antigravity badge reminding readers that pilot sentence/interlinear
/// translations are AI-assisted study drafts and not scholar-reviewed.
class EnglishDraftBanner extends StatelessWidget {
  final AppStrings strings;

  const EnglishDraftBanner({super.key, required this.strings});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Directionality(
      textDirection: strings.lang.textDirection,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: p.border, width: 0.8),
        ),
        child: Row(
          children: [
            Icon(Icons.translate_rounded, size: 15, color: p.accent),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                strings.aiDraftBadge,
                style: TextStyle(
                  fontFamily: AppTypography.uiFont,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w500,
                  color: p.inkMuted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Calm parallel English translation panel tucked subtly beneath a translated
/// Arabic passage so Ibn Hishām's Arabic stays visually dominant.
class ParallelEnglishBlock extends StatelessWidget {
  final String englishText;
  final bool isMatn;

  const ParallelEnglishBlock({
    super.key,
    required this.englishText,
    required this.isMatn,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Container(
        margin: const EdgeInsets.only(top: 8, bottom: 14),
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
        decoration: BoxDecoration(
          color: isMatn ? p.surfaceElevated.withValues(alpha: 0.7) : p.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border(
            left: BorderSide(
              color: isMatn ? p.accent : p.border,
              width: isMatn ? 2.2 : 1.5,
            ),
          ),
        ),
        child: Text(
          englishText,
          style: TextStyle(
            fontFamily: AppTypography.uiFont,
            fontSize: 13.5,
            color: p.inkMuted,
            height: 1.55,
          ),
        ),
      ),
    );
  }
}

/// Clean RTL-flowing interlinear word-by-word view (Arabic word above its
/// concise English gloss). Known *Naḥw* terms get a subtle blue tint; tapping
/// any word opens the offline [WordLookupSheet].
class WordByWordInterlinearView extends StatelessWidget {
  final List<(String, String)> pairs;
  final String fontFamily;
  final double fontSize;
  final bool showTashkeel;
  final bool isMatn;
  final StudyResources resources;
  final ValueChanged<String> onTapWord;

  const WordByWordInterlinearView({
    super.key,
    required this.pairs,
    required this.fontFamily,
    required this.fontSize,
    required this.showTashkeel,
    required this.isMatn,
    required this.resources,
    required this.onTapWord,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final arFontSize = AppTypography.effectiveFontSize(
      fontFamily,
      (fontSize - 1).clamp(15, 28),
    );

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Wrap(
        spacing: 6,
        runSpacing: 10,
        children: pairs.map((pair) {
          final arRaw = pair.$1;
          final enGloss = pair.$2;
          final arDisplay =
              showTashkeel ? arRaw : ArabicTextUtils.stripTashkeel(arRaw);
          final cleaned = ArabicTextUtils.cleanWordForLookup(arRaw);
          final isGlossary = resources.glossary.containsKey(
            ArabicTextUtils.normalizeForSearch(cleaned),
          );

          return Material(
            color: isGlossary
                ? p.accentSoft.withValues(alpha: 0.55)
                : (isMatn
                    ? p.surfaceElevated.withValues(alpha: 0.55)
                    : p.surface.withValues(alpha: 0.7)),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
              side: BorderSide(
                color: isGlossary
                    ? p.accent.withValues(alpha: 0.35)
                    : p.border.withValues(alpha: 0.65),
                width: 0.75,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => onTapWord(cleaned.isNotEmpty ? cleaned : arRaw),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      arDisplay,
                      textDirection: TextDirection.rtl,
                      style: TextStyle(
                        fontFamily: fontFamily,
                        fontSize: arFontSize,
                        fontWeight: isMatn ? FontWeight.w700 : FontWeight.w400,
                        color: isGlossary
                            ? p.accent
                            : (isMatn ? p.readingInkMatn : p.readingInk),
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      enGloss,
                      textDirection: TextDirection.ltr,
                      style: TextStyle(
                        fontFamily: AppTypography.uiFont,
                        fontSize: 10.5,
                        color: p.inkMuted,
                        height: 1.25,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

/// Subtle one-time coverage notice on chapters outside the Ch. 1–5 & Matn pilot.
class PilotCoverageNotice extends StatelessWidget {
  final AppStrings strings;

  const PilotCoverageNotice({super.key, required this.strings});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Directionality(
      textDirection: strings.lang.textDirection,
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: p.border, width: 0.75),
        ),
        child: Text(
          strings.pilotCoverageNote,
          style: TextStyle(
            fontFamily: AppTypography.uiFont,
            fontSize: 12,
            color: p.inkMuted,
            height: 1.45,
          ),
        ),
      ),
    );
  }
}
