import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design/app_colors.dart';
import '../../../core/design/app_typography.dart';
import '../../../core/utils/arabic_text_utils.dart';
import '../../../core/widgets/agy_primitives.dart';
import '../../../data/models/book_models.dart';
import '../../../state/providers.dart';

Future<void> showReaderSettingsSheet(BuildContext context) {
  FocusManager.instance.primaryFocus?.unfocus();
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: false,
    backgroundColor: context.palette.surface,
    builder: (_) => const ReaderSettingsSheet(),
  );
}

class ReaderSettingsSheet extends ConsumerWidget {
  const ReaderSettingsSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final s = ref.watch(readerSettingsProvider);
    final t = ref.watch(appStringsProvider);
    final notifier = ref.read(readerSettingsProvider.notifier);
    final useAr = s.useArabicNumerals;

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.88,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ColoredBox(
              color: p.surface,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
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
                            t.displaySettingsTitle,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: AppTypography.uiFont,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: p.ink,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: notifier.resetTypography,
                          child: Text(t.reset),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            Divider(height: 1, thickness: 0.75, color: p.divider),
            Flexible(
              child: ClipRect(
                child: Scrollbar(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Quick inline font-size stepper (`A−  20  A+`) for effortless live tuning
                        AgyGroupedCard(
                          color: p.surfaceElevated,
                          children: [
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 8,
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: _QuickFontStepButton(
                                      label: 'أ−',
                                      tooltip: t.decreaseFont,
                                      enabled: s.fontSize > 15.0,
                                      onTap: notifier.decreaseFontSize,
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 14),
                                    child: Text(
                                      ArabicTextUtils.formatNumber(
                                        s.fontSize.round(),
                                        useArabicIndic: useAr,
                                      ),
                                      style: TextStyle(
                                        fontFamily: AppTypography.uiFont,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                        color: p.ink,
                                        fontFeatures: const [
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: _QuickFontStepButton(
                                      label: 'أ+',
                                      tooltip: t.increaseFont,
                                      enabled: s.fontSize < 34.0,
                                      onTap: notifier.increaseFontSize,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        AgySectionLabel(t.appearanceSection),
                        AgyGroupedCard(
                          color: p.surfaceElevated,
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(10),
                              child: Row(
                                children: ReadingThemeMode.values.map((mode) {
                                  final mp = AgyPalette.forMode(mode);
                                  final selected = s.themeMode == mode;
                                  return Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 3),
                                      child: Material(
                                        color: mp.canvas,
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(10),
                                          side: BorderSide(
                                            color:
                                                selected ? p.accent : mp.border,
                                            width: selected ? 1.8 : 1,
                                          ),
                                        ),
                                        clipBehavior: Clip.antiAlias,
                                        child: InkWell(
                                          onTap: () =>
                                              notifier.setThemeMode(mode),
                                          child: Padding(
                                            padding: const EdgeInsets.symmetric(
                                              vertical: 10,
                                            ),
                                            child: Text(
                                              t.themeLabel(mode),
                                              textAlign: TextAlign.center,
                                              style: TextStyle(
                                                fontFamily:
                                                    AppTypography.uiFont,
                                                fontSize: 12.5,
                                                fontWeight: selected
                                                    ? FontWeight.w600
                                                    : FontWeight.w400,
                                                color: mp.ink,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),
                          ],
                        ),

                        AgySectionLabel(t.fontSingleSection),
                        AgyGroupedCard(
                          color: p.surfaceElevated,
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(10),
                              child: Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children:
                                    AppTypography.readingFonts.map((font) {
                                  final selected = s.fontFamily == font.family;
                                  return Material(
                                    color: selected ? p.accent : p.surface,
                                    shape: StadiumBorder(
                                      side: BorderSide(
                                        color: selected ? p.accent : p.border,
                                      ),
                                    ),
                                    clipBehavior: Clip.antiAlias,
                                    child: InkWell(
                                      onTap: () {
                                        notifier.setFontFamily(font.family);
                                        notifier.setLineHeight(
                                            font.recommendedLineHeight);
                                      },
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 14,
                                          vertical: 8,
                                        ),
                                        child: Text(
                                          t.fontLabel(font.family),
                                          style: TextStyle(
                                            fontFamily: AppTypography.uiFont,
                                            fontSize: 13,
                                            fontWeight: FontWeight.w500,
                                            color:
                                                selected ? p.onAccent : p.ink,
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),
                          ],
                        ),

                        AgySectionLabel(t.sizeAndSpacingSection),
                        AgyGroupedCard(
                          color: p.surfaceElevated,
                          children: [
                            _CompactSlider(
                              label: t.fontSizeLabel,
                              valueText: ArabicTextUtils.formatNumber(
                                s.fontSize.round(),
                                useArabicIndic: useAr,
                              ),
                              value: s.fontSize,
                              min: 15,
                              max: 34,
                              divisions: 19,
                              onChanged: notifier.setFontSize,
                            ),
                            _CompactSlider(
                              label: t.lineSpacingLabel,
                              valueText: ArabicTextUtils.formatNumber(
                                s.lineHeight.toStringAsFixed(2),
                                useArabicIndic: useAr,
                              ),
                              value: s.lineHeight,
                              min: 1.45,
                              max: 2.5,
                              divisions: 21,
                              onChanged: notifier.setLineHeight,
                            ),
                            _CompactSlider(
                              label: t.pageMarginsLabel,
                              valueText: ArabicTextUtils.formatNumber(
                                s.horizontalMargin.round(),
                                useArabicIndic: useAr,
                              ),
                              value: s.horizontalMargin,
                              min: 12,
                              max: 40,
                              divisions: 14,
                              onChanged: notifier.setHorizontalMargin,
                            ),
                            _CompactSlider(
                              label: t.readingBrightnessLabel,
                              valueText: t.formatPercent(
                                (s.readingBrightness * 100).round(),
                                useArabicIndic: useAr,
                              ),
                              value: s.readingBrightness,
                              min: 0.60,
                              max: 1.0,
                              divisions: 8,
                              onChanged: notifier.setReadingBrightness,
                            ),
                          ],
                        ),

                        AgySectionLabel(t.textOptionsSection),
                        AgyGroupedCard(
                          color: p.surfaceElevated,
                          children: [
                            _ToggleRow(
                              title: t.smartParagraphsToggle,
                              value: s.smartParagraphs,
                              onChanged: (_) =>
                                  notifier.toggleSmartParagraphs(),
                            ),
                            _ToggleRow(
                              title: t.showTashkeelToggle,
                              value: s.showTashkeel,
                              onChanged: (_) => notifier.toggleTashkeel(),
                            ),
                            _ToggleRow(
                              title: t.highlightMatnToggle,
                              value: s.highlightMatn,
                              onChanged: (_) => notifier.toggleHighlightMatn(),
                            ),
                            _ToggleRow(
                              title: t.matnOnlyModeToggle,
                              value: s.matnOnlyMode,
                              onChanged: (_) => notifier.toggleMatnOnlyMode(),
                            ),
                            _ToggleRow(
                              title: t.justifyTextToggle,
                              value: s.justifyText,
                              onChanged: (_) => notifier.toggleJustifyText(),
                            ),
                          ],
                        ),

                        AgySectionLabel(t.readingToolsSection),
                        AgyGroupedCard(
                          color: p.surfaceElevated,
                          children: [
                            _ToggleRow(
                              title: t.focusRulerToggle,
                              value: s.focusRulerMode,
                              onChanged: (_) => notifier.toggleFocusRulerMode(),
                            ),
                            _ToggleRow(
                              title: t.tapEdgesToTurnToggle,
                              value: s.tapEdgesToTurn,
                              onChanged: (_) => notifier.toggleTapEdgesToTurn(),
                            ),
                            _ToggleRow(
                              title: t.keepScreenAwakeToggle,
                              value: s.keepScreenAwake,
                              onChanged: (_) =>
                                  notifier.toggleKeepScreenAwake(),
                            ),
                          ],
                        ),

                        AgySectionLabel(t.englishStudySection),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: AgySegmentedToggle<EnglishReadingMode>(
                            value: s.englishReadingMode,
                            items: [
                              (
                                EnglishReadingMode.arabicOnly,
                                t.englishArabicOnly
                              ),
                              (EnglishReadingMode.parallel, t.englishParallel),
                              (
                                EnglishReadingMode.wordByWord,
                                t.englishWordByWord
                              ),
                            ],
                            onChanged: notifier.setEnglishReadingMode,
                          ),
                        ),
                        AgyGroupedCard(
                          color: p.surfaceElevated,
                          children: [
                            _ToggleRow(
                              title: t.tapWordLookupToggle,
                              value: s.tapWordLookup,
                              onChanged: (_) => notifier.toggleTapWordLookup(),
                            ),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(14, 6, 14, 10),
                              child: Text(
                                t.pilotCoverageNote,
                                style: TextStyle(
                                  fontFamily: AppTypography.uiFont,
                                  fontSize: 11.5,
                                  color: p.inkSubtle,
                                  height: 1.45,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickFontStepButton extends StatelessWidget {
  final String label;
  final String tooltip;
  final bool enabled;
  final VoidCallback onTap;

  const _QuickFontStepButton({
    required this.label,
    required this.tooltip,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: p.surface,
        shape: StadiumBorder(side: BorderSide(color: p.border)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: enabled ? onTap : null,
          child: SizedBox(
            height: 40,
            child: Center(
              child: Text(
                label,
                style: TextStyle(
                  fontFamily: AppTypography.uiFont,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: enabled ? p.ink : p.inkSubtle,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CompactSlider extends StatelessWidget {
  final String label;
  final String valueText;
  final double value;
  final double min;
  final double max;
  final int divisions;
  final ValueChanged<double> onChanged;

  const _CompactSlider({
    required this.label,
    required this.valueText,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 2),
      child: Column(
        children: [
          Row(
            children: [
              Text(
                label,
                style: TextStyle(
                  fontFamily: AppTypography.uiFont,
                  fontSize: 13.5,
                  color: p.ink,
                ),
              ),
              const Spacer(),
              Text(
                valueText,
                style: TextStyle(
                  fontFamily: AppTypography.uiFont,
                  fontSize: 12.5,
                  color: p.inkMuted,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          Slider(
            value: value.clamp(min, max),
            min: min,
            max: max,
            divisions: divisions,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

class _ToggleRow extends StatelessWidget {
  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _ToggleRow({
    required this.title,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return SwitchListTile(
      dense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14),
      title: Text(
        title,
        style: TextStyle(
          fontFamily: AppTypography.uiFont,
          fontSize: 14,
          color: p.ink,
        ),
      ),
      value: value,
      onChanged: onChanged,
    );
  }
}
