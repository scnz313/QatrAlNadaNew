import 'package:flutter/material.dart';

import '../../../core/design/app_colors.dart';
import '../../../core/design/app_typography.dart';

/// Restrained Antigravity-style callout block distinguishing Ibn Hishām's original *Matn*.
/// The Arabic prose and its right-edge accent rule always remain RTL even in English UI mode.
class MatnCard extends StatelessWidget {
  final List<Widget> children;
  final bool highlighted;
  final String label;

  const MatnCard({
    super.key,
    required this.children,
    required this.highlighted,
    this.label = 'المتن',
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

    final radius = BorderRadius.circular(12);
    return Padding(
      padding: const EdgeInsets.only(bottom: 22),
      child: ClipRRect(
        borderRadius: radius,
        child: Container(
          decoration: BoxDecoration(
            color: p.matnSurface,
            borderRadius: radius,
            border: Border.all(color: p.border, width: 0.8),
          ),
          child: Stack(
            children: [
              Positioned(
                top: 0,
                bottom: 0,
                right: 0,
                width: 2.5,
                child: ColoredBox(color: p.accent),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 18, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      label,
                      style: TextStyle(
                        fontFamily: AppTypography.uiFont,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: p.inkMuted,
                      ),
                    ),
                    const SizedBox(height: 8),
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
            ],
          ),
        ),
      ),
    );
  }
}
