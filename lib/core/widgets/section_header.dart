import 'package:flutter/material.dart';

import '../design/app_colors.dart';
import '../design/app_typography.dart';
import 'islamic_ornaments.dart';

/// Consistent Arabic section heading with subtle geometric rosette marker.
class SectionHeader extends StatelessWidget {
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;
  final IconData actionIcon;
  final String? trailingMeta;

  const SectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
    this.actionIcon = Icons.chevron_right_rounded,
    this.trailingMeta,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Row(
      children: [
        GeometricRosette(size: 13, color: p.brassAccent, strokeWidth: 1.1),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              fontFamily: AppTypography.uiFont,
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: p.ink,
            ),
          ),
        ),
        if (trailingMeta != null)
          Text(
            trailingMeta!,
            style: TextStyle(
              fontFamily: AppTypography.uiFont,
              fontSize: 12.5,
              color: p.inkSubtle,
              fontWeight: FontWeight.w500,
            ),
          ),
        if (actionLabel != null && onAction != null)
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  actionLabel!,
                  style: TextStyle(
                    fontFamily: AppTypography.uiFont,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: p.dewInk,
                  ),
                ),
                const SizedBox(width: 3),
                Icon(actionIcon, size: 17, color: p.dewInk),
              ],
            ),
          ),
      ],
    );
  }
}
