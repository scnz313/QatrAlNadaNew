import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design/app_colors.dart';
import '../../core/design/app_spacing.dart';
import '../../core/design/app_typography.dart';
import '../../core/utils/arabic_text_utils.dart';
import '../../core/widgets/arabic_card.dart';
import '../../core/widgets/islamic_ornaments.dart';
import '../../core/widgets/section_header.dart';
import '../../data/book_catalog.dart';
import '../../state/providers.dart';

/// Authentic literary & historical monograph screen for Sharḥ Qaṭr al-Nadā wa-Ball al-Ṣadā.
class BookOverviewScreen extends ConsumerWidget {
  final VoidCallback? onStartReading;

  const BookOverviewScreen({super.key, this.onStartReading});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final useAr = ref.watch(readerSettingsProvider).useArabicNumerals;

    return Scaffold(
      appBar: AppBar(title: const Text('عن الكتاب والمؤلف')),
      body: PaperTextureBackground(
        enabled: ref.watch(readerSettingsProvider).showPaperTexture,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.xxxl,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppSpacing.maxReaderContentWidth,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Center(child: QatrMedallion(size: 118)),
                  const SizedBox(height: 16),
                  Text(
                    BookCatalog.bookTitleAr,
                    textAlign: TextAlign.center,
                    style: AppTypography.displayTitle(
                      fontSize: 30,
                      color: p.ink,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    BookCatalog.authorNameAr,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: AppTypography.classicReadingFont,
                      fontSize: 17,
                      color: p.dewInk,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    BookCatalog.authorYearsAr,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: AppTypography.uiFont,
                      fontSize: 12.5,
                      color: p.inkSubtle,
                    ),
                  ),
                  if (onStartReading != null) ...[
                    const SizedBox(height: 18),
                    Center(
                      child: FilledButton.icon(
                        onPressed: () {
                          Navigator.of(context).pop();
                          onStartReading!.call();
                        },
                        icon: const Icon(Icons.auto_stories_rounded, size: 19),
                        label: const Text('فتح الكتاب للقراءة'),
                      ),
                    ),
                  ],
                  const OrnamentalRule(),

                  // Authentic quote from Ibn Hisham's own opening
                  ArabicCard(
                    color: p.matnWash,
                    borderColor: p.matnBorder,
                    child: Column(
                      children: [
                        Text(
                          '«فهذه نُكَتٌ حرَّرتُها على مقدِّمتي المسماة بـ"قطر الندى وبلّ الصدى"، رافعةً لحجابها، كاشفةً لنقابها، مكمِّلةً لشواهدها، متمِّمةً لفوائدها، كافيةً لمن اقتصر عليها، وافيةً ببُغْية مَنْ جنح من طلاب علم العربية إليها.»',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: AppTypography.classicReadingFont,
                            fontSize: 17,
                            color: p.ink,
                            height: 1.85,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'ابن هشام الأنصاري — مطلع شرح قطر الندى',
                          style: TextStyle(
                            fontFamily: AppTypography.uiFont,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: p.matnRubric,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 22),
                  const SectionHeader(title: 'التعريف بالكتاب ومكانته'),
                  const SizedBox(height: 10),
                  ArabicCard(
                    child: Text(
                      '«شرح قطر الندى وبلّ الصدى» من أوسع كتب النحو العربي انتشاراً وتدريساً عبر القرون. صاغ الإمام ابن هشام أولاً أصله الموجز «متن قطر الندى»، ثم وضع عليه شرحاً سلساً محرَّراً يتناول أبواب النحو بدءاً من الكلمة والكلام، مروراً بالإعراب والمعارف والنواسخ والمرفوعات والمنصوبات والمخفوضات والتوابع، وختاماً بالعدد وموانع الصرف والتعجب والوقف وهمزة الوصل.',
                      style: TextStyle(
                        fontFamily: AppTypography.uiFont,
                        fontSize: 14,
                        color: p.ink,
                        height: 1.8,
                      ),
                    ),
                  ),

                  const SizedBox(height: 22),
                  const SectionHeader(title: 'موقعه في التدرّج النحوي'),
                  const SizedBox(height: 10),
                  ArabicCard(
                    child: Column(
                      children: [
                        _ladderStep(p, '١', 'متن الآجرومية', 'المرحلة التمهيدية في مبادئ النحو', false),
                        const Divider(height: 16),
                        _ladderStep(p, '٢', 'قطر الندى وبلّ الصدى', 'المرحلة الوسطى — محور هذا التطبيق', true),
                        const Divider(height: 16),
                        _ladderStep(p, '٣', 'شذور الذهب', 'توسّع أوسع في الشواهد والمسائل', false),
                        const Divider(height: 16),
                        _ladderStep(p, '٤', 'أوضح المسالك إلى ألفية ابن مالك', 'المرحلة المتقدمة في الصناعة النحوية', false),
                      ],
                    ),
                  ),

                  const SizedBox(height: 22),
                  const SectionHeader(title: 'ترجمة المؤلف'),
                  const SizedBox(height: 10),
                  ArabicCard(
                    child: Text(
                      'هو جمال الدين أبو محمد عبد الله بن يوسف بن أحمد بن هشام الأنصاري المصري، وُلد بالقاهرة سنة ٧٠٨ هـ (١٣٠٩ م) وتوفي بها سنة ٧٦١ هـ (١٣٦٠ م). عُرف بتحقيقه الدقيق لعبارة النحو العربي واستيعابه لمذاهب البصريين والكوفيين، ومن أشهر مصنفاته أيضاً: «مغني اللبيب عن كتب الأعاريب»، و«شذور الذهب»، و«أوضح المسالك».',
                      style: TextStyle(
                        fontFamily: AppTypography.uiFont,
                        fontSize: 14,
                        color: p.ink,
                        height: 1.8,
                      ),
                    ),
                  ),

                  const SizedBox(height: 22),
                  const SectionHeader(title: 'أبرز الشروح والحواشي والتحقيقات'),
                  const SizedBox(height: 10),
                  ArabicCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _bulletItem(p, '«مجيب الندا إلى شرح قطر الندى» للفاكهي (ت ٩٧٢ هـ).'),
                        _bulletItem(p, '«مغيث الندا» للخطيب الشربيني (ت ٩٧٧ هـ).'),
                        _bulletItem(p, '«حاشية السجاعي» (ت ١١٧٧ هـ) وعليها تعليق شيخ الأزهر الأنبابي.'),
                        _bulletItem(p, '«حاشية الألوسي» (ت ١٢٧٠ هـ) وحاشية محمد بن عاشور.'),
                        _bulletItem(p, '«تحقيق محمد محيي الدين عبد الحميد» ومعه كتاب «سبيل الهدى».'),
                        _bulletItem(p, '«معالم الاهتدا شرح شواهد قطر الندى» لابن مكي التوزري.'),
                      ],
                    ),
                  ),

                  const SizedBox(height: 22),
                  const SectionHeader(title: 'ملاحظة تحريرية حول النسخة الرقمية'),
                  const SizedBox(height: 10),
                  ArabicCard(
                    color: p.dewWash.withValues(alpha: 0.45),
                    borderColor: p.dewInk.withValues(alpha: 0.25),
                    child: Text(
                      'يحتوي التطبيق على ${ArabicTextUtils.formatNumber(90, useArabicIndic: useAr)} فصلاً موزَّعة على ${ArabicTextUtils.formatNumber(10, useArabicIndic: useAr)} أبواب كبرى. لم تُغيَّر ألفاظ المؤلف في ملف البيانات الأصلي، مع إبراز عبارات «المتن» المتحقق منها بإطار محمّر، وإصلاح ٥ أخطاء مطبعية في عناوين الفهرس الرقمي و٣ حروف مقتطعة عند فواصل التقطيع الرقمي.',
                      style: TextStyle(
                        fontFamily: AppTypography.uiFont,
                        fontSize: 13.5,
                        color: p.inkMuted,
                        height: 1.75,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _ladderStep(
    QatrPalette p,
    String step,
    String title,
    String desc,
    bool isCurrent,
  ) {
    return Row(
      children: [
        Container(
          width: 30,
          height: 30,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isCurrent ? p.dewInk : p.surfaceSunken,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            step,
            style: TextStyle(
              fontFamily: AppTypography.uiFont,
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: isCurrent ? p.onDewInk : p.inkMuted,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontFamily: AppTypography.classicReadingFont,
                  fontSize: 16.5,
                  fontWeight: FontWeight.w700,
                  color: isCurrent ? p.dewInk : p.ink,
                ),
              ),
              Text(
                desc,
                style: TextStyle(
                  fontFamily: AppTypography.uiFont,
                  fontSize: 12,
                  color: p.inkMuted,
                ),
              ),
            ],
          ),
        ),
        if (isCurrent)
          Icon(Icons.star_rounded, size: 18, color: p.brassAccent),
      ],
    );
  }

  Widget _bulletItem(QatrPalette p, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 7),
            child: GeometricRosette(size: 8, color: p.brassAccent),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontFamily: AppTypography.uiFont,
                fontSize: 13.5,
                color: p.ink,
                height: 1.6,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
