import 'package:material_ui/material_ui.dart';

import '../../../core/design/app_colors.dart';
import '../../../core/design/app_typography.dart';

/// Quiet editorial distinction for Ibn Hishām's original *Matn* with no loud
/// vertical accent bars or nested card borders.
/// The Arabic prose always remains RTL even in English UI mode.
class MatnCard extends StatelessWidget {
  final List<Widget> children;
  final bool highlighted;
  final String label;
  final TextDirection? labelDirection;

  const MatnCard({
    super.key,
    required this.children,
    required this.highlighted,
    this.label = 'المتن',
    this.labelDirection,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    if (!highlighted) {
      return Directionality(
        textDirection: TextDirection.rtl,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      );
    }

    final labelWidget = Text(
      label,
      style: TextStyle(
        fontFamily: AppTypography.uiFont,
        fontSize: 11,
        fontWeight: FontWeight.w500,
        color: p.inkSubtle,
      ),
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
        decoration: BoxDecoration(
          color: p.matnSurface,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            labelDirection != null
                ? Directionality(
                    textDirection: labelDirection!,
                    child: labelWidget,
                  )
                : labelWidget,
            const SizedBox(height: 10),
            Directionality(
              textDirection: TextDirection.rtl,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: children,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
