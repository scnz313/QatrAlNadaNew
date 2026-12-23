import 'package:flutter/material.dart';

import '../../../core/design/app_colors.dart';
import '../../../core/design/app_typography.dart';
import '../../../core/widgets/agy_primitives.dart';

Future<void> showEditorialInfoSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: context.palette.surface,
    builder: (ctx) {
      final p = ctx.palette;
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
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
                  tooltip: 'إغلاق',
                  size: 34,
                  onPressed: () => Navigator.of(ctx).pop(),
                ),
                Expanded(
                  child: Text(
                    'منهج عرض النص',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: AppTypography.uiFont,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: p.ink,
                    ),
                  ),
                ),
                const SizedBox(width: 34),
              ],
            ),
            const SizedBox(height: 16),
            AgyGroupedCard(
              color: p.surfaceElevated,
              children: [
                _note(
                  p,
                  'أصل النص',
                  'النص الرقمي الكامل المتداول من كتاب «شرح قطر الندى وبلّ الصدى» للإمام ابن هشام الأنصاري (٩٠ فصلاً، مشكولاً) دون تعديل في أسلوب المؤلف.',
                ),
                _note(
                  p,
                  'تمييز المتن والشرح',
                  'يُميّز «المتن» (أصل قطر الندى) بشريط جانبي هادئ وفصل عن «الشرح» فقط في المواضع المتحقق كونها من ألفاظ المتن.',
                ),
                _note(
                  p,
                  'التصحيحات الطباعية',
                  'صُحّحت ٥ أخطاء إملائية في عناوين الفهرس الرقمي (الأساء، الاشارة، المسثنى، المجروف، العلة السابعة) وأُعيدت ٣ حروف مقتطعة بسبب تقطيع الملف الرقمي (هَذَا، وَالْمَفْعُول، النَّعْت).',
                ),
              ],
            ),
          ],
        ),
      );
    },
  );
}

Widget _note(AgyPalette p, String title, String body) {
  return Padding(
    padding: const EdgeInsets.all(14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontFamily: AppTypography.uiFont,
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
            color: p.ink,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          body,
          style: TextStyle(
            fontFamily: AppTypography.uiFont,
            fontSize: 13,
            color: p.inkMuted,
            height: 1.6,
          ),
        ),
      ],
    ),
  );
}
