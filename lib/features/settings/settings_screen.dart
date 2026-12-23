import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design/app_colors.dart';
import '../../core/design/app_spacing.dart';
import '../../core/design/app_typography.dart';
import '../../core/utils/arabic_text_utils.dart';
import '../../core/widgets/arabic_card.dart';
import '../../core/widgets/islamic_ornaments.dart';
import '../../core/widgets/section_header.dart';
import '../../state/providers.dart';
import '../reader/widgets/matn_card.dart';

/// Polished Arabic Settings screen with live typography & Matn/Sharh preview card.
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

    const previewMatnRaw = 'فَأَمَّا الاِسْمُ فَيُعْرَفُ بِأَلْ كَالرَّجُلِ وَالتَّنْوِينِ كَرَجُلٍ.';
    const previewSharhRaw =
        'وَيَرْتَقِي الطَّالِبُ فِي النَّحْوِ بِتَحْرِيرِ الْقَاعِدَةِ ثُمَّ فَهْمِ شَرْحِهَا وَشَوَاهِدِهَا.';
    final previewMatn = s.showTashkeel
        ? previewMatnRaw
        : ArabicTextUtils.stripTashkeel(previewMatnRaw);
    final previewSharh = s.showTashkeel
        ? previewSharhRaw
        : ArabicTextUtils.stripTashkeel(previewSharhRaw);

    return PaperTextureBackground(
      enabled: s.showPaperTexture,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppSpacing.maxShellContentWidth,
          ),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.xxxl,
            ),
            children: [
              Text(
                'الإعدادات والمظهر',
                style: TextStyle(
                  fontFamily: AppTypography.uiFont,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: p.ink,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'خصّص الورق والخطوط وطريقة عرض المتن والشرح',
                style: TextStyle(
                  fontFamily: AppTypography.uiFont,
                  fontSize: 12.5,
                  color: p.inkMuted,
                ),
              ),
              const SizedBox(height: 18),

              // Live Reading Preview Card
              ArabicCard(
                color: p.canvas,
                borderColor: p.brassAccent.withValues(alpha: 0.45),
                padding: EdgeInsets.symmetric(
                  horizontal: s.horizontalMargin.clamp(12.0, 28.0),
                  vertical: 16,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        GeometricRosette(size: 11, color: p.brassAccent),
                        const SizedBox(width: 6),
                        Text(
                          'معاينة مباشرة لصفحة القراءة',
                          style: TextStyle(
                            fontFamily: AppTypography.uiFont,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: p.inkSubtle,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    MatnCard(
                      highlighted: s.highlightMatn,
                      children: [
                        Text(
                          previewMatn,
                          textAlign: s.justifyText
                              ? TextAlign.justify
                              : TextAlign.right,
                          style: AppTypography.readingBody(
                            fontFamily: s.fontFamily,
                            fontSize: s.fontSize,
                            lineHeight: s.lineHeight,
                            color: s.highlightMatn && !p.isDark
                                ? const Color(0xFF2B1C16)
                                : p.ink,
                            fontWeight: s.highlightMatn
                                ? FontWeight.w700
                                : FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                    if (!s.matnOnlyMode)
                      Padding(
                        padding: EdgeInsets.only(
                          top: s.highlightMatn ? 0 : 8,
                        ),
                        child: Text(
                          previewSharh,
                          textAlign: s.justifyText
                              ? TextAlign.justify
                              : TextAlign.right,
                          style: AppTypography.readingBody(
                            fontFamily: s.fontFamily,
                            fontSize: s.fontSize,
                            lineHeight: s.lineHeight,
                            color: p.inkMuted,
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 22),
              const SectionHeader(title: 'ثيمات القراءة والورق'),
              const SizedBox(height: 12),
              LayoutBuilder(
                builder: (context, constraints) {
                  final cols = constraints.maxWidth >= 600 ? 4 : 2;
                  return GridView.builder(
                    itemCount: ReadingThemeMode.values.length,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: cols,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      mainAxisExtent: 74,
                    ),
                    itemBuilder: (context, idx) {
                      final mode = ReadingThemeMode.values[idx];
                      final mp = QatrPalette.forMode(mode);
                      final selected = s.themeMode == mode;
                      return InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () => notifier.setThemeMode(mode),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: mp.canvas,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: selected ? p.dewInk : mp.hairline,
                              width: selected ? 2.2 : 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  color: mp.dewInk,
                                  borderRadius: BorderRadius.circular(9),
                                ),
                                child: Center(
                                  child: Text(
                                    'ض',
                                    style: TextStyle(
                                      fontFamily:
                                          AppTypography.classicReadingFont,
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700,
                                      color: mp.onDewInk,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      mode.labelAr,
                                      style: TextStyle(
                                        fontFamily: AppTypography.uiFont,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: mp.ink,
                                      ),
                                    ),
                                    Text(
                                      mode.subtitleAr,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontFamily: AppTypography.uiFont,
                                        fontSize: 10.5,
                                        color: mp.inkMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),

              const SizedBox(height: 24),
              SectionHeader(
                title: 'الخطوط العربية',
                actionLabel: 'افتراضي',
                actionIcon: Icons.restart_alt_rounded,
                onAction: notifier.resetTypography,
              ),
              const SizedBox(height: 10),
              ArabicCard(
                padding: const EdgeInsets.all(6),
                child: Column(
                  children: AppTypography.readingFonts.map((font) {
                    final selected = s.fontFamily == font.family;
                    return InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () {
                        notifier.setFontFamily(font.family);
                        notifier.setLineHeight(font.recommendedLineHeight);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 11,
                        ),
                        decoration: BoxDecoration(
                          color: selected
                              ? p.dewWash.withValues(alpha: 0.7)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              selected
                                  ? Icons.radio_button_checked_rounded
                                  : Icons.radio_button_off_rounded,
                              size: 20,
                              color: selected ? p.dewInk : p.inkSubtle,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    font.labelAr,
                                    style: TextStyle(
                                      fontFamily: AppTypography.uiFont,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: p.ink,
                                    ),
                                  ),
                                  Text(
                                    font.subtitleAr,
                                    style: TextStyle(
                                      fontFamily: AppTypography.uiFont,
                                      fontSize: 11.5,
                                      color: p.inkSubtle,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              font.sample,
                              style: TextStyle(
                                fontFamily: font.family,
                                fontSize: 15.5,
                                color: selected ? p.dewInk : p.inkMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),

              const SizedBox(height: 16),
              ArabicCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _labeledSlider(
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
                    const SizedBox(height: 8),
                    _labeledSlider(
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
                    const SizedBox(height: 8),
                    _labeledSlider(
                      p,
                      'هوامش الصفحة',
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
                  ],
                ),
              ),

              const SizedBox(height: 22),
              const SectionHeader(title: 'خيارات العرض والتحقيق'),
              const SizedBox(height: 10),
              ArabicCard(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                child: Column(
                  children: [
                    SwitchListTile(
                      title: const Text('إظهار التشكيل الكامل'),
                      subtitle: const Text('عرض الحركات كما وردت في أصل الكتاب'),
                      value: s.showTashkeel,
                      onChanged: (_) => notifier.toggleTashkeel(),
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      title: const Text('تمييز المتن عن الشرح'),
                      subtitle: const Text('إبراز عبارات متن قطر الندى بإطار محمّر'),
                      value: s.highlightMatn,
                      onChanged: (_) => notifier.toggleHighlightMatn(),
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      title: const Text('الأرقام العربية الهندية (١٢٣)'),
                      subtitle: const Text('استخدام الأرقام المشرقية المتّبعة في طبعات القاهرة'),
                      value: s.useArabicNumerals,
                      onChanged: (_) => notifier.toggleArabicNumerals(),
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      title: const Text('ضبط محاذاة الفقرات'),
                      subtitle: const Text('تسوية هوامش السطور يميناً ويساراً'),
                      value: s.justifyText,
                      onChanged: (_) => notifier.toggleJustifyText(),
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      title: const Text('ملمس الورق القطني'),
                      subtitle: const Text('خامة بصرية رقيقة لتخفيف إجهاد العين'),
                      value: s.showPaperTexture,
                      onChanged: (_) => notifier.togglePaperTexture(),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),
              const SectionHeader(title: 'حول التطبيق والكتاب'),
              const SizedBox(height: 10),
              ArabicCard(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Column(
                  children: [
                    ListTile(
                      leading: Icon(Icons.history_edu_rounded, color: p.dewInk),
                      title: const Text('عن الكتاب والمؤلف'),
                      subtitle: const Text('ابن هشام الأنصاري · مكانة الكتاب وشروحه'),
                      trailing: Icon(Icons.chevron_right_rounded, color: p.inkSubtle),
                      onTap: onOpenBookOverview,
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: Icon(Icons.people_outline_rounded, color: p.dewInk),
                      title: const Text('عن المطوّرين'),
                      subtitle: const Text('Mohammad Usman Bhat · Hashim Hameem'),
                      trailing: Icon(Icons.chevron_right_rounded, color: p.inkSubtle),
                      onTap: onOpenDevelopers,
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: Icon(Icons.privacy_tip_outlined, color: p.dewInk),
                      title: const Text('سياسة الخصوصية'),
                      subtitle: const Text('تخزين محلي كامل دون جمع بيانات'),
                      trailing: Icon(Icons.chevron_right_rounded, color: p.inkSubtle),
                      onTap: onOpenPrivacyPolicy,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Center(
                child: Column(
                  children: [
                    const OrnamentalRule(padding: EdgeInsets.only(bottom: 12)),
                    Text(
                      'الإصدار ${ArabicTextUtils.formatNumber('3.0.0', useArabicIndic: useAr)}',
                      style: TextStyle(
                        fontFamily: AppTypography.uiFont,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: p.inkMuted,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'تجربة قراءة عربية أصيلة · يعمل بالكامل دون اتصال',
                      style: TextStyle(
                        fontFamily: AppTypography.uiFont,
                        fontSize: 11.5,
                        color: p.inkSubtle,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _labeledSlider(
    QatrPalette p,
    String label,
    String valueLabel,
    double value,
    double min,
    double max,
    int divisions,
    ValueChanged<double> onChanged,
  ) {
    return Column(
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
              valueLabel,
              style: TextStyle(
                fontFamily: AppTypography.uiFont,
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: p.dewInk,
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
    );
  }
}
