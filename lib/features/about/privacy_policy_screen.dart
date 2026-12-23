import 'package:flutter/material.dart';

import '../../core/design/app_colors.dart';
import '../../core/design/app_spacing.dart';
import '../../core/design/app_typography.dart';
import '../../core/widgets/arabic_card.dart';
import '../../core/widgets/islamic_ornaments.dart';

/// Native Arabic Privacy Policy reflecting 100% offline local storage.
class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Scaffold(
      appBar: AppBar(title: const Text('سياسة الخصوصية')),
      body: PaperTextureBackground(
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
                  Text(
                    'آخر تحديث: ديسمبر ٢٠٢٦',
                    style: TextStyle(
                      fontFamily: AppTypography.uiFont,
                      fontSize: 12.5,
                      color: p.inkSubtle,
                    ),
                  ),
                  const SizedBox(height: 14),
                  _section(
                    p,
                    'مقدمة',
                    'نحترم خصوصية قرّاء تطبيق «شرح قطر الندى وبلّ الصدى». صُمّم هذا التطبيق ليكون تجربة قراءة علمية هادئة تحفظ خصوصيتك بالكامل دون تتبع أو إعلانات.',
                  ),
                  _section(
                    p,
                    'البيانات التي لا نجمعها',
                    'لا يطلب التطبيق إنشاء حساب، ولا يجمع أي بيانات شخصية، ولا يرسل سجل القراءة أو التظليلات أو عمليات البحث إلى أي خوادم خارجية.',
                  ),
                  _section(
                    p,
                    'التخزين المحلي على جهازك',
                    'تُحفظ إعدادات الخط والمظهر، وآخر موضع للقراءة، والعلامات المرجعية، والتظليلات والحواشي الشخصية، وسجل القراءة محلياً فقط على جهازك.',
                  ),
                  _section(
                    p,
                    'الخدمات الخارجية',
                    'يعمل التطبيق بالكامل دون اتصال بالإنترنت. ولا تُفتح الروابط الخارجية إلا عند نقرك الصريح عليها في صفحة «عن المطوّرين».',
                  ),
                  _section(
                    p,
                    'التواصل',
                    'لأي استفسارات تتعلّق بسياسة الخصوصية:\nUSMAN BHAT\napps.usmanbhatt@gmail.com',
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _section(QatrPalette p, String title, String body) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: ArabicCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontFamily: AppTypography.uiFont,
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: p.dewInk,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              body,
              style: TextStyle(
                fontFamily: AppTypography.uiFont,
                fontSize: 13.5,
                color: p.inkMuted,
                height: 1.75,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
