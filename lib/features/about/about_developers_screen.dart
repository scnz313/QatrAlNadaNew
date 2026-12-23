import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/design/app_colors.dart';
import '../../core/design/app_typography.dart';
import '../../core/widgets/agy_primitives.dart';

class AboutDevelopersScreen extends StatelessWidget {
  const AboutDevelopersScreen({super.key});

  Future<void> _openUrl(BuildContext context, String url) async {
    final ok =
        await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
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
                    'عن المطوّرين',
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
                  const AgySectionLabel('المطوّر الأصلي'),
                  AgyGroupedCard(
                    color: p.surface,
                    children: [
                      ListTile(
                        title: const Text('Mohammad Usman Bhat'),
                        subtitle: const Text(
                            'مطوّر تطبيقات وبرمجيات من كشمير'),
                        trailing: Icon(Icons.open_in_new_rounded,
                            size: 17, color: p.inkSubtle),
                        onTap: () => _openUrl(
                          context,
                          'https://portfolio-mohammad.web.app/',
                        ),
                      ),
                      ListTile(
                        dense: true,
                        title: const Text('GitHub'),
                        trailing: Icon(Icons.chevron_right_rounded,
                            size: 18, color: p.inkSubtle),
                        onTap: () => _openUrl(
                          context,
                          'https://github.com/Usman-bhat',
                        ),
                      ),
                      ListTile(
                        dense: true,
                        title: const Text('LinkedIn'),
                        trailing: Icon(Icons.chevron_right_rounded,
                            size: 18, color: p.inkSubtle),
                        onTap: () => _openUrl(
                          context,
                          'https://www.linkedin.com/in/usman-bhat/',
                        ),
                      ),
                      ListTile(
                        dense: true,
                        title: const Text('Play Store'),
                        trailing: Icon(Icons.chevron_right_rounded,
                            size: 18, color: p.inkSubtle),
                        onTap: () => _openUrl(
                          context,
                          'https://play.google.com/store/apps/developer?id=Ehsan_apps',
                        ),
                      ),
                    ],
                  ),
                  const AgySectionLabel('المساهمون'),
                  AgyGroupedCard(
                    color: p.surface,
                    children: [
                      ListTile(
                        title: const Text('Hashim Hameem'),
                        subtitle: const Text('تحسين تجربة الاستخدام والوظائف'),
                        trailing: Icon(Icons.open_in_new_rounded,
                            size: 17, color: p.inkSubtle),
                        onTap: () => _openUrl(
                          context,
                          'https://github.com/HASHIM-HAMEEM',
                        ),
                      ),
                      ListTile(
                        dense: true,
                        title: const Text('LinkedIn'),
                        trailing: Icon(Icons.chevron_right_rounded,
                            size: 18, color: p.inkSubtle),
                        onTap: () => _openUrl(
                          context,
                          'https://www.linkedin.com/in/hashim-hameem-318029239',
                        ),
                      ),
                      ListTile(
                        dense: true,
                        title: const Text('X'),
                        trailing: Icon(Icons.chevron_right_rounded,
                            size: 18, color: p.inkSubtle),
                        onTap: () => _openUrl(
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
    );
  }
}
