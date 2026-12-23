import 'package:flutter/material.dart';

import '../../core/design/app_colors.dart';
import '../../core/design/app_typography.dart';
import '../../core/widgets/agy_primitives.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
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
                    'سياسة الخصوصية',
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
                padding: const EdgeInsets.all(16),
                children: [
                  AgyGroupedCard(
                    color: p.surface,
                    children: [
                      _item(p, 'الخصوصية أولاً',
                          'لا يطلب التطبيق حساباً ولا يجمع أي بيانات شخصية ولا يتتبع استخدامك.'),
                      _item(p, 'تخزين محلي فقط',
                          'تُحفظ الإعدادات وموضع القراءة والعلامات والملاحظات محلياً على جهازك بالكامل.'),
                      _item(p, 'العمل دون اتصال',
                          'يعمل التطبيق بالكامل دون إنترنت. ولا تُفتح الروابط الخارجية إلا عند نقرك عليها.'),
                      _item(p, 'التواصل',
                          'USMAN BHAT · apps.usmanbhatt@gmail.com'),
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

  Widget _item(AgyPalette p, String title, String body) {
    return Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontFamily: AppTypography.uiFont,
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: p.ink,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            body,
            style: TextStyle(
              fontFamily: AppTypography.uiFont,
              fontSize: 13.5,
              color: p.inkMuted,
              height: 1.65,
            ),
          ),
        ],
      ),
    );
  }
}
