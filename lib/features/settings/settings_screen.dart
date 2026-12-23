import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design/app_colors.dart';
import '../../core/design/app_typography.dart';
import '../../core/utils/arabic_text_utils.dart';
import '../../core/widgets/agy_primitives.dart';
import '../../state/providers.dart';

/// Pure Antigravity Mobile-style Settings screen pushed from Home's gear icon.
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
    final notifier = ref.read(readerSettingsProvider.notifier);
    final useAr = s.useArabicNumerals;

    const sampleMatn = 'فَأَمَّا الاِسْمُ فَيُعْرَفُ بِأَلْ كَالرَّجُلِ وَالتَّنْوِينِ كَرَجُلٍ.';
    final displayed =
        s.showTashkeel ? sampleMatn : ArabicTextUtils.stripTashkeel(sampleMatn);

    return Scaffold(
      backgroundColor: p.canvas,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
              child: Row(
                children: [
                  AgyCircleButton(
                    icon: Icons.arrow_back_rounded,
                    tooltip: 'رجوع',
                    size: 36,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'الإعدادات',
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
                    child: const Text('افتراضي'),
                  ),
                ],
              ),
            ),
            Divider(height: 0.75, color: p.divider),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 36),
                children: [
                  // Minimal live preview
                  AgyGroupedCard(
                    color: p.surface,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          displayed,
                          textAlign:
                              s.justifyText ? TextAlign.justify : TextAlign.right,
                          style: AppTypography.readingBody(
                            fontFamily: s.fontFamily,
                            fontSize: s.fontSize,
                            lineHeight: s.lineHeight,
                            color: p.ink,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const AgySectionLabel('المظهر'),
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
                          mode.labelAr,
                          style: TextStyle(
                            fontFamily: AppTypography.uiFont,
                            fontSize: 14,
                            fontWeight:
                                selected ? FontWeight.w600 : FontWeight.w400,
                            color: p.ink,
                          ),
                        ),
                        subtitle: Text(
                          mode.subtitleAr,
                          style: TextStyle(
                            fontFamily: AppTypography.uiFont,
                            fontSize: 12,
                            color: p.inkMuted,
                          ),
                        ),
                        trailing: selected
                            ? Icon(Icons.check_rounded,
                                size: 19, color: p.accent)
                            : null,
                        onTap: () => notifier.setThemeMode(mode),
                      );
                    }).toList(),
                  ),

                  const AgySectionLabel('الخطوط'),
                  AgyGroupedCard(
                    color: p.surface,
                    children: AppTypography.readingFonts.map((font) {
                      final selected = s.fontFamily == font.family;
                      return ListTile(
                        dense: true,
                        title: Text(
                          font.labelAr,
                          style: TextStyle(
                            fontFamily: AppTypography.uiFont,
                            fontSize: 14,
                            fontWeight:
                                selected ? FontWeight.w600 : FontWeight.w400,
                            color: p.ink,
                          ),
                        ),
                        subtitle: Text(
                          font.subtitleAr,
                          style: TextStyle(
                            fontFamily: AppTypography.uiFont,
                            fontSize: 12,
                            color: p.inkMuted,
                          ),
                        ),
                        trailing: selected
                            ? Icon(Icons.check_rounded,
                                size: 19, color: p.accent)
                            : Text(
                                font.sample,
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

                  const AgySectionLabel('تخصيص القراءة'),
                  AgyGroupedCard(
                    color: p.surface,
                    children: [
                      _sliderTile(
                        p,
                        'حجم الخط',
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
                        'تباعد الأسطر',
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
                      SwitchListTile(
                        dense: true,
                        title: Text(
                          'إظهار التشكيل',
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
                          'تمييز المتن عن الشرح',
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
                          'الأرقام العربية الهندية',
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
                          'ضبط محاذاة السطور',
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

                  const AgySectionLabel('حول'),
                  AgyGroupedCard(
                    color: p.surface,
                    children: [
                      ListTile(
                        dense: true,
                        title: const Text('عن الكتاب والمؤلف'),
                        trailing: Icon(
                          Icons.chevron_right_rounded,
                          size: 18,
                          color: p.inkSubtle,
                        ),
                        onTap: onOpenBookOverview,
                      ),
                      ListTile(
                        dense: true,
                        title: const Text('عن المطوّرين'),
                        trailing: Icon(
                          Icons.chevron_right_rounded,
                          size: 18,
                          color: p.inkSubtle,
                        ),
                        onTap: onOpenDevelopers,
                      ),
                      ListTile(
                        dense: true,
                        title: const Text('سياسة الخصوصية'),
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
                      'الإصدار ${ArabicTextUtils.formatNumber('3.1.0', useArabicIndic: useAr)}',
                      style: TextStyle(
                        fontFamily: AppTypography.uiFont,
                        fontSize: 12,
                        color: p.inkSubtle,
                      ),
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
