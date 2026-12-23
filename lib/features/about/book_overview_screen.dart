import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design/app_colors.dart';
import '../../core/design/app_typography.dart';
import '../../core/widgets/agy_primitives.dart';
import '../../data/book_catalog.dart';

/// Clean, zero-slop Book Overview screen matching Antigravity Mobile aesthetics.
class BookOverviewScreen extends ConsumerWidget {
  final VoidCallback? onStartReading;

  const BookOverviewScreen({super.key, this.onStartReading});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;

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
                  Text(
                    'عن الكتاب والمؤلف',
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
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 36),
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
                              BookCatalog.bookTitleAr,
                              style: TextStyle(
                                fontFamily: AppTypography.uiFont,
                                fontSize: 19,
                                fontWeight: FontWeight.w700,
                                color: p.ink,
                              ),
                            ),
                            Text(
                              '${BookCatalog.authorShortAr} · ${BookCatalog.authorYearsAr}',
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
                      alignment: Alignment.centerRight,
                      child: FilledButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                          onStartReading!.call();
                        },
                        child: const Text('فتح الكتاب'),
                      ),
                    ),
                  ],
                  const AgySectionLabel('عن الكتاب'),
                  AgyGroupedCard(
                    color: p.surface,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(14),
                        child: Text(
                          '«شرح قطر الندى وبلّ الصدى» من أوسع كتب النحو العربي انتشاراً وتدريساً. صاغ الإمام ابن هشام أولاً أصله الموجز «متن قطر الندى»، ثم وضع عليه شرحاً محرَّراً يتناول أبواب النحو من الكلمة والكلام حتى العدد وموانع الصرف والتعجب والوقف وهمزة الوصل.',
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
                  const AgySectionLabel('التدرّج النحوي'),
                  AgyGroupedCard(
                    color: p.surface,
                    children: const [
                      _StepRow(number: '١', title: 'متن الآجرومية', current: false),
                      _StepRow(number: '٢', title: 'قطر الندى وبلّ الصدى', current: true),
                      _StepRow(number: '٣', title: 'شذور الذهب', current: false),
                      _StepRow(number: '٤', title: 'أوضح المسالك إلى ألفية ابن مالك', current: false),
                    ],
                  ),
                  const AgySectionLabel('ترجمة المؤلف'),
                  AgyGroupedCard(
                    color: p.surface,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(14),
                        child: Text(
                          'جمال الدين أبو محمد عبد الله بن يوسف بن أحمد بن هشام الأنصاري المصري، وُلد بالقاهرة سنة ٧٠٨ هـ (١٣٠٩ م) وتوفي بها سنة ٧٦١ هـ (١٣٦٠ م). من أشهر مؤلفاته: «مغني اللبيب»، و«شذور الذهب»، و«أوضح المسالك».',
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
                  const AgySectionLabel('أبرز الشروح والتحقيقات'),
                  AgyGroupedCard(
                    color: p.surface,
                    children: [
                      _plainRow(p, '«مجيب الندا» للفاكهي (ت ٩٧٢ هـ)'),
                      _plainRow(p, '«مغيث الندا» للخطيب الشربيني (ت ٩٧٧ هـ)'),
                      _plainRow(p, '«حاشية السجاعي» (ت ١١٧٧ هـ)'),
                      _plainRow(p, '«حاشية الألوسي» وحاشية ابن عاشور'),
                      _plainRow(p, 'تحقيق محمد محيي الدين عبد الحميد'),
                    ],
                  ),
                ],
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
