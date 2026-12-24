import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design/app_colors.dart';
import '../../../core/design/app_typography.dart';
import '../../../core/utils/arabic_text_utils.dart';
import '../../../core/widgets/agy_primitives.dart';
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
          maxHeight: MediaQuery.sizeOf(context).height * 0.85,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
          child: Column(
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
                            padding: const EdgeInsets.symmetric(horizontal: 3),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(10),
                              onTap: () => notifier.setThemeMode(mode),
                              child: Container(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 10),
                                decoration: BoxDecoration(
                                  color: mp.canvas,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: selected ? p.accent : mp.border,
                                    width: selected ? 1.8 : 1,
                                  ),
                                ),
                                child: Text(
                                  t.themeLabel(mode),
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontFamily: AppTypography.uiFont,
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
                      children: AppTypography.readingFonts.map((font) {
                        final selected = s.fontFamily == font.family;
                        return InkWell(
                          borderRadius: BorderRadius.circular(999),
                          onTap: () {
                            notifier.setFontFamily(font.family);
                            notifier.setLineHeight(font.recommendedLineHeight);
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: selected ? p.accent : p.surface,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: selected ? p.accent : p.border,
                              ),
                            ),
                            child: Text(
                              t.fontLabel(font.family),
                              style: TextStyle(
                                fontFamily: AppTypography.uiFont,
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: selected ? p.onAccent : p.ink,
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
                ],
              ),
              AgySectionLabel(t.textOptionsSection),
              AgyGroupedCard(
                color: p.surfaceElevated,
                children: [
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
            ],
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
