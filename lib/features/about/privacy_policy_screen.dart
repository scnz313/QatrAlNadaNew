import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design/app_colors.dart';
import '../../core/design/app_typography.dart';
import '../../core/widgets/agy_primitives.dart';
import '../../state/providers.dart';

class PrivacyPolicyScreen extends ConsumerWidget {
  const PrivacyPolicyScreen({super.key});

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
                    t.privacyPolicy,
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
                    AgyGroupedCard(
                      color: p.surface,
                      children: t.privacyItems
                          .map((item) => _item(p, item.$1, item.$2))
                          .toList(),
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
