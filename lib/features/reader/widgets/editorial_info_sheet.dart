import 'package:flutter/material.dart';

import '../../../core/design/app_colors.dart';
import '../../../core/design/app_spacing.dart';
import '../../../core/design/app_typography.dart';
import '../../../core/widgets/islamic_ornaments.dart';

/// Transparent scholarly note documenting edition provenance, Matn/Sharh tagging,
/// and the 3 clipped-character split restorations + 5 OCR title corrections.
Future<void> showEditorialInfoSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (ctx) {
      final p = ctx.palette;
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          12,
          AppSpacing.lg,
          AppSpacing.xl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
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
            const SizedBox(height: 16),
            Row(
              children: [
                GeometricRosette(size: 16, color: p.brassAccent),
                const SizedBox(width: 8),
                Text(
                  'منهج عرض النص والتوثيق',
                  style: TextStyle(
                    fontFamily: AppTypography.uiFont,
                    fontSize: 17.5,
                    fontWeight: FontWeight.w700,
                    color: p.ink,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            _infoBlock(
              p,
              'أصل النص والطبعة المعتمدة',
              'يعتمد التطبيق على النص الرقمي الكامل المتداول من كتاب «شرح قطر الندى وبلّ الصدى» للإمام ابن هشام الأنصاري (٩٠ فصلاً، مشكولاً)، دون تغيير في أسلوب المؤلف أو معانيه.',
            ),
            _infoBlock(
              p,
              'التمييز بين المتن والشرح',
              'يحاكي الإطار المحمّر تقاليد طبعات المطبعة الأميرية ببولاق في التمييز بين «المتن» (أصل قطر الندى الموجز) و«الشرح» (توضيح ابن هشام وتفصيلاته وشواهده). ولا يُوسم بالإطار إلا ما تحقّق كونه من ألفاظ المتن.',
            ),
            _infoBlock(
              p,
              'تصحيح أخطاء الفهرسة والقطع الطباعي',
              'أُصلحت ٥ أخطاء إملائية في عناوين الفهرس الرقمي (الأساء → الأسماء، الاشارة → الإشارة، المسثنى → المستثنى، المجروف → المجرور، العلة السابعة → العلة السابعة: الجمع)، وأُعيدت ٣ حروف مقتطعة بسبب تقطيع الملف الرقمي (هَذَا، وَالْمَفْعُول، النَّعْت)، مع إبقاء نصّ الكتاب الأصلي محفوظاً كما هو في ملف البيانات.',
            ),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('حسناً'),
            ),
          ],
        ),
      );
    },
  );
}

Widget _infoBlock(QatrPalette p, String title, String body) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.canvas,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: p.hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontFamily: AppTypography.uiFont,
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: p.dewInk,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            body,
            style: TextStyle(
              fontFamily: AppTypography.uiFont,
              fontSize: 13,
              color: p.inkMuted,
              height: 1.65,
            ),
          ),
        ],
      ),
    ),
  );
}
