import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/design/app_colors.dart';
import '../../core/design/app_typography.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/widgets/agy_primitives.dart';
import '../../state/providers.dart';

class AboutDevelopersScreen extends ConsumerWidget {
  const AboutDevelopersScreen({super.key});

  Future<void> _openUrl(
    BuildContext context,
    AppStrings t,
    String url,
  ) async {
    var ok = false;
    try {
      ok = await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {
      ok = false;
    }
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(t.openUrlError(url))),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final t = ref.watch(appStringsProvider);
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;

    return Scaffold(
      backgroundColor: p.canvas,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
              child: Row(
                children: [
                  AgyCircleButton(
                    icon: Icons.arrow_back_rounded,
                    tooltip: t.back,
                    size: 36,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    t.aboutDevelopers,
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
              child: Scrollbar(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(16, 16, 16, bottomInset + 24),
                  children: [
                    AgySectionLabel(t.originalDeveloper),
                    AgyGroupedCard(
                      color: p.surface,
                      children: [
                        ListTile(
                          title: const Text('Mohammad Usman Bhat'),
                          subtitle: Text(t.devUsmanRole),
                          trailing: Icon(
                            Icons.open_in_new_rounded,
                            size: 17,
                            color: p.inkSubtle,
                          ),
                          onTap: () => _openUrl(
                            context,
                            t,
                            'https://portfolio-mohammad.web.app/',
                          ),
                        ),
                        ListTile(
                          dense: true,
                          title: const Text('GitHub'),
                          trailing: Icon(
                            Icons.chevron_right_rounded,
                            size: 18,
                            color: p.inkSubtle,
                          ),
                          onTap: () => _openUrl(
                            context,
                            t,
                            'https://github.com/Usman-bhat',
                          ),
                        ),
                        ListTile(
                          dense: true,
                          title: const Text('LinkedIn'),
                          trailing: Icon(
                            Icons.chevron_right_rounded,
                            size: 18,
                            color: p.inkSubtle,
                          ),
                          onTap: () => _openUrl(
                            context,
                            t,
                            'https://www.linkedin.com/in/usman-bhat/',
                          ),
                        ),
                        ListTile(
                          dense: true,
                          title: const Text('Play Store'),
                          trailing: Icon(
                            Icons.chevron_right_rounded,
                            size: 18,
                            color: p.inkSubtle,
                          ),
                          onTap: () => _openUrl(
                            context,
                            t,
                            'https://play.google.com/store/apps/developer?id=Ehsan_apps',
                          ),
                        ),
                      ],
                    ),
                    AgySectionLabel(t.contributors),
                    AgyGroupedCard(
                      color: p.surface,
                      children: [
                        ListTile(
                          title: const Text('Hashim Hameem'),
                          subtitle: Text(t.devHashimRole),
                          trailing: Icon(
                            Icons.open_in_new_rounded,
                            size: 17,
                            color: p.inkSubtle,
                          ),
                          onTap: () => _openUrl(
                            context,
                            t,
                            'https://github.com/HASHIM-HAMEEM',
                          ),
                        ),
                        ListTile(
                          dense: true,
                          title: const Text('LinkedIn'),
                          trailing: Icon(
                            Icons.chevron_right_rounded,
                            size: 18,
                            color: p.inkSubtle,
                          ),
                          onTap: () => _openUrl(
                            context,
                            t,
                            'https://www.linkedin.com/in/hashim-hameem-318029239',
                          ),
                        ),
                        ListTile(
                          dense: true,
                          title: const Text('X'),
                          trailing: Icon(
                            Icons.chevron_right_rounded,
                            size: 18,
                            color: p.inkSubtle,
                          ),
                          onTap: () => _openUrl(
                            context,
                            t,
                            'https://x.com/HashimScnz',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
