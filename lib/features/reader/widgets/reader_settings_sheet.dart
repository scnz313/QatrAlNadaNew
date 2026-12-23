import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design/app_colors.dart';
import '../../../core/design/app_spacing.dart';
import '../../../core/design/app_typography.dart';
import '../../../core/utils/arabic_text_utils.dart';
import '../../../state/providers.dart';

/// Opens the live typography, theme, and reading-mode sheet inside the reader.
Future<void> showReaderSettingsSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => const ReaderSettingsSheet(),
  );
}

class ReaderSettingsSheet extends ConsumerWidget {
  const ReaderSettingsSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final settings = ref.watch(readerSettingsProvider);
    final notifier = ref.read(readerSettingsProvider.notifier);
    final useAr = settings.useArabicNumerals;

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.86,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            10,
            AppSpacing.lg,
            AppSpacing.xl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4.5,
                  decoration: BoxDecoration(
                    color: p.hairline,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'تخصيص تجربة القراءة',
                      style: TextStyle(
                        fontFamily: AppTypography.uiFont,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: p.ink,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: notifier.resetTypography,
                    child: const Text('استعادة الافتراضي'),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Theme Palette Row
              Text(
                'لون الورق والمظهر',
                style: TextStyle(
                  fontFamily: AppTypography.uiFont,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: p.inkMuted,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: ReadingThemeMode.values.map((mode) {
                  final modePalette = QatrPalette.forMode(mode);
                  final selected = settings.themeMode == mode;
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => notifier.setThemeMode(mode),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(vertical: 11),
                          decoration: BoxDecoration(
                            color: modePalette.canvas,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: selected
                                  ? p.dewInk
                                  : modePalette.hairline,
                              width: selected ? 2.2 : 1,
                            ),
                          ),
                          child: Column(
                            children: [
                              Text(
                                'أب',
                                style: TextStyle(
                                  fontFamily: AppTypography.classicReadingFont,
                                  fontSize: 19,
                                  fontWeight: FontWeight.w700,
                                  color: modePalette.ink,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                mode.labelAr,
                                style: TextStyle(
                                  fontFamily: AppTypography.uiFont,
                                  fontSize: 11.5,
                                  fontWeight: selected
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: modePalette.inkMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 20),
              Text(
                'الخط العربي',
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
                children: AppTypography.readingFonts.map((font) {
                  final selected = settings.fontFamily == font.family;
                  return ChoiceChip(
                    label: Text(
                      font.labelAr,
                      style: TextStyle(
                        fontFamily: AppTypography.uiFont,
                        fontSize: 13.5,
                        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                        color: selected ? p.onDewInk : p.ink,
                      ),
                    ),
                    selected: selected,
                    showCheckmark: false,
                    selectedColor: p.dewInk,
                    backgroundColor: p.canvas,
                    side: BorderSide(color: selected ? p.dewInk : p.hairline),
                    onSelected: (_) {
                      notifier.setFontFamily(font.family);
                      notifier.setLineHeight(font.recommendedLineHeight);
                    },
                  );
                }).toList(),
              ),

              const SizedBox(height: 20),
              _SliderRow(
                label: 'حجم الخط',
                valueText: ArabicTextUtils.formatNumber(
                  settings.fontSize.round(),
                  useArabicIndic: useAr,
                ),
                value: settings.fontSize,
                min: 15,
                max: 34,
                divisions: 19,
                leadingIcon: Icons.text_decrease_rounded,
                trailingIcon: Icons.text_increase_rounded,
                onChanged: notifier.setFontSize,
              ),
              const SizedBox(height: 10),
              _SliderRow(
                label: 'تباعد الأسطر',
                valueText: ArabicTextUtils.formatNumber(
                  settings.lineHeight.toStringAsFixed(2),
                  useArabicIndic: useAr,
                ),
                value: settings.lineHeight,
                min: 1.45,
                max: 2.5,
                divisions: 21,
                leadingIcon: Icons.format_line_spacing_rounded,
                trailingIcon: Icons.unfold_more_rounded,
                onChanged: notifier.setLineHeight,
              ),
              const SizedBox(height: 10),
              _SliderRow(
                label: 'هوامش الصفحة',
                valueText: ArabicTextUtils.formatNumber(
                  settings.horizontalMargin.round(),
                  useArabicIndic: useAr,
                ),
                value: settings.horizontalMargin,
                min: 12,
                max: 40,
                divisions: 14,
                leadingIcon: Icons.width_normal_rounded,
                trailingIcon: Icons.width_wide_rounded,
                onChanged: notifier.setHorizontalMargin,
              ),

              const Divider(height: 28),
              _SwitchRow(
                title: 'إظهار التشكيل (الحركات)',
                subtitle: 'عرض الضبط الأصلي للنص أو إخفاؤه للمطالعة السريعة',
                value: settings.showTashkeel,
                onChanged: (_) => notifier.toggleTashkeel(),
              ),
              _SwitchRow(
                title: 'تمييز المتن عن الشرح',
                subtitle: 'إبراز أصل «قطر الندى» بإطار كلاسيكي محمّر',
                value: settings.highlightMatn,
                onChanged: (_) => notifier.toggleHighlightMatn(),
              ),
              _SwitchRow(
                title: 'وضع المتن فقط (للمراجعة)',
                subtitle: 'الاقتصار على قواعد المتن الموجزة دون الشرح',
                value: settings.matnOnlyMode,
                onChanged: (_) => notifier.toggleMatnOnlyMode(),
              ),
              _SwitchRow(
                title: 'ضبط محاذاة السطور',
                subtitle: 'مواءمة طرفي الفقرة كصفحات الكتب المطبوعة',
                value: settings.justifyText,
                onChanged: (_) => notifier.toggleJustifyText(),
              ),
              _SwitchRow(
                title: 'ملمس الورق الخفيف',
                subtitle: 'إضفاء خامة هادئة شبيهة بالورق القطني',
                value: settings.showPaperTexture,
                onChanged: (_) => notifier.togglePaperTexture(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SliderRow extends StatelessWidget {
  final String label;
  final String valueText;
  final double value;
  final double min;
  final double max;
  final int divisions;
  final IconData leadingIcon;
  final IconData trailingIcon;
  final ValueChanged<double> onChanged;

  const _SliderRow({
    required this.label,
    required this.valueText,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.leadingIcon,
    required this.trailingIcon,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text(
              label,
              style: TextStyle(
                fontFamily: AppTypography.uiFont,
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: p.ink,
              ),
            ),
            const Spacer(),
            Text(
              valueText,
              style: TextStyle(
                fontFamily: AppTypography.uiFont,
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: p.dewInk,
              ),
            ),
          ],
        ),
        Row(
          children: [
            Icon(leadingIcon, size: 17, color: p.inkSubtle),
            Expanded(
              child: Slider(
                value: value.clamp(min, max),
                min: min,
                max: max,
                divisions: divisions,
                onChanged: onChanged,
              ),
            ),
            Icon(trailingIcon, size: 17, color: p.inkSubtle),
          ],
        ),
      ],
    );
  }
}

class _SwitchRow extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SwitchRow({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(
        title,
        style: TextStyle(
          fontFamily: AppTypography.uiFont,
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: p.ink,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          fontFamily: AppTypography.uiFont,
          fontSize: 12,
          color: p.inkSubtle,
        ),
      ),
      value: value,
      onChanged: onChanged,
    );
  }
}
