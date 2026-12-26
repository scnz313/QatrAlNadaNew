import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design/app_colors.dart';
import '../../core/design/app_typography.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/utils/arabic_text_utils.dart';
import '../../core/widgets/agy_primitives.dart';
import '../../data/models/book_models.dart';
import '../../state/providers.dart';

/// Pure Antigravity Mobile-style Settings screen with Language switcher (`العربية` / `English`),
/// themes, Arabic fonts, full typography controls (including margins), and About links.
class SettingsScreen extends ConsumerWidget {
  final VoidCallback onOpenBookOverview;
  final VoidCallback onOpenDevelopers;
  final VoidCallback onOpenPrivacyPolicy;

  const SettingsScreen({
    super.key,
    required this.onOpenBookOverview,
    required this.onOpenDevelopers,
    required this.onOpenPrivacyPolicy,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final s = ref.watch(readerSettingsProvider);
    final t = ref.watch(appStringsProvider);
    final notifier = ref.read(readerSettingsProvider.notifier);
    final useAr = s.useArabicNumerals;

    const sampleMatn =
        'فَأَمَّا الاِسْمُ فَيُعْرَفُ بِأَلْ كَالرَّجُلِ وَالتَّنْوِينِ كَرَجُلٍ.';
    final displayed =
        s.showTashkeel ? sampleMatn : ArabicTextUtils.stripTashkeel(sampleMatn);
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
                  Expanded(
                    child: Text(
                      t.settings,
                      style: TextStyle(
                        fontFamily: AppTypography.uiFont,
                        fontSize: 16.5,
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
            ),
            Divider(height: 0.75, color: p.divider),
            Expanded(
              child: Scrollbar(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(16, 12, 16, bottomInset + 32),
                  children: [
                    // Minimal live Arabic preview
                    AgyGroupedCard(
                      color: p.surface,
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Directionality(
                            textDirection: TextDirection.rtl,
                            child: Text(
                              displayed,
                              textAlign: s.justifyText
                                  ? TextAlign.justify
                                  : TextAlign.right,
                              style: AppTypography.readingBody(
                                fontFamily: s.fontFamily,
                                fontSize: s.fontSize,
                                lineHeight: s.lineHeight,
                                color: p.readingInk,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    AgySectionLabel(t.languageSection),
                    AgyGroupedCard(
                      color: p.surface,
                      children: AppLanguage.values.map((lang) {
                        final selected = t.lang == lang;
                        return ListTile(
                          dense: true,
                          leading: Icon(
                            Icons.language_rounded,
                            size: 19,
                            color: selected ? p.accent : p.inkMuted,
                          ),
                          title: Text(
                            lang.nativeLabel,
                            style: TextStyle(
                              fontFamily: AppTypography.uiFont,
                              fontSize: 14,
                              fontWeight:
                                  selected ? FontWeight.w600 : FontWeight.w400,
                              color: p.ink,
                            ),
                          ),
                          subtitle: Text(
                            lang.secondaryLabel,
                            style: TextStyle(
                              fontFamily: AppTypography.uiFont,
                              fontSize: 12,
                              color: p.inkMuted,
                            ),
                          ),
                          trailing: selected
                              ? Icon(
                                  Icons.check_rounded,
                                  size: 19,
                                  color: p.accent,
                                )
                              : null,
                          onTap: () => notifier.setAppLanguage(lang),
                        );
                      }).toList(),
                    ),

                    AgySectionLabel(t.appearanceSection),
                    AgyGroupedCard(
                      color: p.surface,
                      children: ReadingThemeMode.values.map((mode) {
                        final selected = s.themeMode == mode;
                        final mp = AgyPalette.forMode(mode);
                        return ListTile(
                          dense: true,
                          leading: Container(
                            width: 22,
                            height: 22,
                            decoration: BoxDecoration(
                              color: mp.canvas,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: selected ? p.accent : p.border,
                                width: selected ? 2 : 1,
                              ),
                            ),
                          ),
                          title: Text(
                            t.themeLabel(mode),
                            style: TextStyle(
                              fontFamily: AppTypography.uiFont,
                              fontSize: 14,
                              fontWeight:
                                  selected ? FontWeight.w600 : FontWeight.w400,
                              color: p.ink,
                            ),
                          ),
                          subtitle: Text(
                            t.themeSubtitle(mode),
                            style: TextStyle(
                              fontFamily: AppTypography.uiFont,
                              fontSize: 12,
                              color: p.inkMuted,
                            ),
                          ),
                          trailing: selected
                              ? Icon(
                                  Icons.check_rounded,
                                  size: 19,
                                  color: p.accent,
                                )
                              : null,
                          onTap: () => notifier.setThemeMode(mode),
                        );
                      }).toList(),
                    ),

                    AgySectionLabel(t.fontsSection),
                    AgyGroupedCard(
                      color: p.surface,
                      children: AppTypography.readingFonts.map((font) {
                        final selected = s.fontFamily == font.family;
                        return ListTile(
                          dense: true,
                          title: Text(
                            t.fontLabel(font.family),
                            style: TextStyle(
                              fontFamily: AppTypography.uiFont,
                              fontSize: 14,
                              fontWeight:
                                  selected ? FontWeight.w600 : FontWeight.w400,
                              color: p.ink,
                            ),
                          ),
                          subtitle: Text(
                            t.fontSubtitle(font.family),
                            style: TextStyle(
                              fontFamily: AppTypography.uiFont,
                              fontSize: 12,
                              color: p.inkMuted,
                            ),
                          ),
                          trailing: selected
                              ? Icon(
                                  Icons.check_rounded,
                                  size: 19,
                                  color: p.accent,
                                )
                              : Text(
                                  font.sample,
                                  textDirection: TextDirection.rtl,
                                  style: TextStyle(
                                    fontFamily: font.family,
                                    fontSize: 14,
                                    color: p.inkSubtle,
                                  ),
                                ),
                          onTap: () {
                            notifier.setFontFamily(font.family);
                            notifier.setLineHeight(font.recommendedLineHeight);
                          },
                        );
                      }).toList(),
                    ),

                    AgySectionLabel(t.readingOptionsSection),
                    AgyGroupedCard(
                      color: p.surface,
                      children: [
                        _sliderTile(
                          p,
                          t.fontSizeLabel,
                          ArabicTextUtils.formatNumber(
                            s.fontSize.round(),
                            useArabicIndic: useAr,
                          ),
                          s.fontSize,
                          15,
                          34,
                          19,
                          notifier.setFontSize,
                        ),
                        _sliderTile(
                          p,
                          t.lineSpacingLabel,
                          ArabicTextUtils.formatNumber(
                            s.lineHeight.toStringAsFixed(2),
                            useArabicIndic: useAr,
                          ),
                          s.lineHeight,
                          1.45,
                          2.5,
                          21,
                          notifier.setLineHeight,
                        ),
                        _sliderTile(
                          p,
                          t.pageMarginsLabel,
                          ArabicTextUtils.formatNumber(
                            s.horizontalMargin.round(),
                            useArabicIndic: useAr,
                          ),
                          s.horizontalMargin,
                          12,
                          40,
                          14,
                          notifier.setHorizontalMargin,
                        ),
                        _sliderTile(
                          p,
                          t.readingBrightnessLabel,
                          t.formatPercent(
                            (s.readingBrightness * 100).round(),
                            useArabicIndic: useAr,
                          ),
                          s.readingBrightness,
                          0.60,
                          1.0,
                          8,
                          notifier.setReadingBrightness,
                        ),
                        SwitchListTile(
                          dense: true,
                          title: Text(
                            t.smartParagraphsToggle,
                            style: TextStyle(
                              fontFamily: AppTypography.uiFont,
                              fontSize: 14,
                              color: p.ink,
                            ),
                          ),
                          value: s.smartParagraphs,
                          onChanged: (_) => notifier.toggleSmartParagraphs(),
                        ),
                        SwitchListTile(
                          dense: true,
                          title: Text(
                            t.showTashkeelToggle,
                            style: TextStyle(
                              fontFamily: AppTypography.uiFont,
                              fontSize: 14,
                              color: p.ink,
                            ),
                          ),
                          value: s.showTashkeel,
                          onChanged: (_) => notifier.toggleTashkeel(),
                        ),
                        SwitchListTile(
                          dense: true,
                          title: Text(
                            t.highlightMatnToggle,
                            style: TextStyle(
                              fontFamily: AppTypography.uiFont,
                              fontSize: 14,
                              color: p.ink,
                            ),
                          ),
                          value: s.highlightMatn,
                          onChanged: (_) => notifier.toggleHighlightMatn(),
                        ),
                        SwitchListTile(
                          dense: true,
                          title: Text(
                            t.arabicNumeralsToggle,
                            style: TextStyle(
                              fontFamily: AppTypography.uiFont,
                              fontSize: 14,
                              color: p.ink,
                            ),
                          ),
                          value: s.useArabicNumerals,
                          onChanged: (_) => notifier.toggleArabicNumerals(),
                        ),
                        SwitchListTile(
                          dense: true,
                          title: Text(
                            t.justifyTextToggle,
                            style: TextStyle(
                              fontFamily: AppTypography.uiFont,
                              fontSize: 14,
                              color: p.ink,
                            ),
                          ),
                          value: s.justifyText,
                          onChanged: (_) => notifier.toggleJustifyText(),
                        ),
                      ],
                    ),

                    AgySectionLabel(t.readingToolsSection),
                    AgyGroupedCard(
                      color: p.surface,
                      children: [
                        SwitchListTile(
                          dense: true,
                          title: Text(
                            t.focusRulerToggle,
                            style: TextStyle(
                              fontFamily: AppTypography.uiFont,
                              fontSize: 14,
                              color: p.ink,
                            ),
                          ),
                          value: s.focusRulerMode,
                          onChanged: (_) => notifier.toggleFocusRulerMode(),
                        ),
                        SwitchListTile(
                          dense: true,
                          title: Text(
                            t.tapEdgesToTurnToggle,
                            style: TextStyle(
                              fontFamily: AppTypography.uiFont,
                              fontSize: 14,
                              color: p.ink,
                            ),
                          ),
                          value: s.tapEdgesToTurn,
                          onChanged: (_) => notifier.toggleTapEdgesToTurn(),
                        ),
                        SwitchListTile(
                          dense: true,
                          title: Text(
                            t.keepScreenAwakeToggle,
                            style: TextStyle(
                              fontFamily: AppTypography.uiFont,
                              fontSize: 14,
                              color: p.ink,
                            ),
                          ),
                          value: s.keepScreenAwake,
                          onChanged: (_) => notifier.toggleKeepScreenAwake(),
                        ),
                      ],
                    ),

                    AgySectionLabel(t.englishStudySection),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: AgySegmentedToggle<EnglishReadingMode>(
                        value: s.englishReadingMode,
                        items: [
                          (EnglishReadingMode.arabicOnly, t.englishArabicOnly),
                          (EnglishReadingMode.parallel, t.englishParallel),
                          (EnglishReadingMode.wordByWord, t.englishWordByWord),
                        ],
                        onChanged: notifier.setEnglishReadingMode,
                      ),
                    ),
                    AgyGroupedCard(
                      color: p.surface,
                      children: [
                        SwitchListTile(
                          dense: true,
                          title: Text(
                            t.tapWordLookupToggle,
                            style: TextStyle(
                              fontFamily: AppTypography.uiFont,
                              fontSize: 14,
                              color: p.ink,
                            ),
                          ),
                          value: s.tapWordLookup,
                          onChanged: (_) => notifier.toggleTapWordLookup(),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                          child: Text(
                            t.pilotCoverageNote,
                            style: TextStyle(
                              fontFamily: AppTypography.uiFont,
                              fontSize: 12,
                              color: p.inkSubtle,
                              height: 1.45,
                            ),
                          ),
                        ),
                      ],
                    ),

                    AgySectionLabel(t.aboutSection),
                    AgyGroupedCard(
                      color: p.surface,
                      children: [
                        ListTile(
                          dense: true,
                          title: Text(t.aboutBookAndAuthor),
                          trailing: Icon(
                            Icons.chevron_right_rounded,
                            size: 18,
                            color: p.inkSubtle,
                          ),
                          onTap: onOpenBookOverview,
                        ),
                        ListTile(
                          dense: true,
                          title: Text(t.aboutDevelopers),
                          trailing: Icon(
                            Icons.chevron_right_rounded,
                            size: 18,
                            color: p.inkSubtle,
                          ),
                          onTap: onOpenDevelopers,
                        ),
                        ListTile(
                          dense: true,
                          title: Text(t.privacyPolicy),
                          trailing: Icon(
                            Icons.chevron_right_rounded,
                            size: 18,
                            color: p.inkSubtle,
                          ),
                          onTap: onOpenPrivacyPolicy,
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Center(
                      child: Text(
                        t.versionLabel('3.9.0', useArabicIndic: useAr),
                        style: TextStyle(
                          fontFamily: AppTypography.uiFont,
                          fontSize: 12,
                          color: p.inkSubtle,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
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

  Widget _sliderTile(
    AgyPalette p,
    String label,
    String valueLabel,
    double value,
    double min,
    double max,
    int divisions,
    ValueChanged<double> onChanged,
  ) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      child: Column(
        children: [
          Row(
            children: [
              Text(
                label,
                style: TextStyle(
                  fontFamily: AppTypography.uiFont,
                  fontSize: 14,
                  color: p.ink,
                ),
              ),
              const Spacer(),
              Text(
                valueLabel,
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
