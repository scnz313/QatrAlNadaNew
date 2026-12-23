import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/design/app_colors.dart';
import '../../core/design/app_spacing.dart';
import '../../core/design/app_typography.dart';
import '../../core/widgets/arabic_card.dart';
import '../../core/widgets/islamic_ornaments.dart';

/// Respectfully preserves and elevates original developer & contributor credits.
class AboutDevelopersScreen extends StatelessWidget {
  const AboutDevelopersScreen({super.key});

  Future<void> _openUrl(BuildContext context, String url) async {
    final uri = Uri.parse(url);
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تعذّر فتح الرابط: $url')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Scaffold(
      appBar: AppBar(title: const Text('عن المطوّرين')),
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
                  Center(
                    child: Text(
                      'السَّلَامُ عَلَيْكُمْ وَرَحْمَةُ اللَّهِ وَبَرَكَاتُهُ',
                      textAlign: TextAlign.center,
                      style: AppTypography.classicalHeading(
                        fontSize: 21,
                        color: p.dewInk,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  ArabicCard(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      children: [
                        Text(
                          'Mohammad Usman Bhat',
                          style: TextStyle(
                            fontFamily: AppTypography.uiFont,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: p.ink,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'مطوّر التطبيق الأصلي — مطوّر برمجيات وتطبيقات جوال من كشمير مهتم بتيسير الوصول إلى كتب التراث العربي.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: AppTypography.uiFont,
                            fontSize: 13.5,
                            color: p.inkMuted,
                            height: 1.65,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          alignment: WrapAlignment.center,
                          children: [
                            _linkChip(
                              p,
                              Icons.work_outline_rounded,
                              'LinkedIn',
                              () => _openUrl(
                                context,
                                'https://www.linkedin.com/in/usman-bhat/',
                              ),
                            ),
                            _linkChip(
                              p,
                              Icons.code_rounded,
                              'GitHub',
                              () => _openUrl(
                                context,
                                'https://github.com/Usman-bhat',
                              ),
                            ),
                            _linkChip(
                              p,
                              Icons.alternate_email_rounded,
                              'X',
                              () => _openUrl(
                                context,
                                'https://twitter.com/m_usmanbhat',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 10,
                          runSpacing: 8,
                          alignment: WrapAlignment.center,
                          children: [
                            OutlinedButton(
                              onPressed: () => _openUrl(
                                context,
                                'https://portfolio-mohammad.web.app/',
                              ),
                              child: const Text('معرض الأعمال'),
                            ),
                            OutlinedButton(
                              onPressed: () => _openUrl(
                                context,
                                'https://play.google.com/store/apps/developer?id=Ehsan_apps',
                              ),
                              child: const Text('تطبيقات أخرى'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  ArabicCard(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      children: [
                        Text(
                          'Hashim Hameem',
                          style: TextStyle(
                            fontFamily: AppTypography.uiFont,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: p.ink,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'مساهم في تطوير التطبيق وتحسين تجربة الاستخدام والتصفّح والوظائف.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: AppTypography.uiFont,
                            fontSize: 13.5,
                            color: p.inkMuted,
                            height: 1.65,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          alignment: WrapAlignment.center,
                          children: [
                            _linkChip(
                              p,
                              Icons.work_outline_rounded,
                              'LinkedIn',
                              () => _openUrl(
                                context,
                                'https://www.linkedin.com/in/hashim-hameem-318029239',
                              ),
                            ),
                            _linkChip(
                              p,
                              Icons.code_rounded,
                              'GitHub',
                              () => _openUrl(
                                context,
                                'https://github.com/HASHIM-HAMEEM',
                              ),
                            ),
                            _linkChip(
                              p,
                              Icons.alternate_email_rounded,
                              'X',
                              () => _openUrl(
                                context,
                                'https://x.com/HashimScnz',
                              ),
                            ),
                          ],
                        ),
                      ],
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

  Widget _linkChip(
    QatrPalette p,
    IconData icon,
    String label,
    VoidCallback onTap,
  ) {
    return ActionChip(
      avatar: Icon(icon, size: 16, color: p.dewInk),
      label: Text(label),
      backgroundColor: p.canvas,
      side: BorderSide(color: p.hairline),
      onPressed: onTap,
    );
  }
}
