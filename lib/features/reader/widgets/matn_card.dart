import 'package:flutter/material.dart';

import '../../../core/design/app_colors.dart';
import '../../../core/design/app_spacing.dart';
import '../../../core/design/app_typography.dart';
import '../../../core/widgets/islamic_ornaments.dart';

/// Authentic Bulaq-Press-inspired container for Ibn Hishām's concise original *Matn*.
class MatnCard extends StatelessWidget {
  final List<Widget> children;
  final bool highlighted;

  const MatnCard({
    super.key,
    required this.children,
    required this.highlighted,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    if (!highlighted) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      );
    }

    final radius = BorderRadius.circular(AppSpacing.radiusMd);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xl),
      child: ClipRRect(
        borderRadius: radius,
        child: Container(
          decoration: BoxDecoration(
            color: p.matnWash,
            borderRadius: radius,
            border: Border.all(
              color: p.matnBorder.withValues(alpha: 0.7),
              width: 1,
            ),
          ),
          child: Stack(
            children: [
              // Rubricated right manuscript bar (RTL start edge)
              Positioned(
                top: 0,
                bottom: 0,
                right: 0,
                width: 4,
                child: ColoredBox(color: p.matnRubric),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 16, 20, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        GeometricRosette(
                          size: 11,
                          color: p.matnRubric,
                          strokeWidth: 1.1,
                        ),
                        const SizedBox(width: 7),
                        Text(
                          'المَتْن  ·  أَصْلُ قَطْرِ النَّدَى',
                          style: TextStyle(
                            fontFamily: AppTypography.uiFont,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: p.matnRubric,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Container(
                            height: 0.7,
                            color: p.matnBorder.withValues(alpha: 0.6),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ...children,
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
