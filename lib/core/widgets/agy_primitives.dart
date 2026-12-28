import 'package:material_ui/material_ui.dart';

import '../design/app_colors.dart';
import '../design/app_typography.dart';

/// Exact 36–38px circular hairline icon button seen in Antigravity Mobile headers.
class AgyCircleButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final double size;
  final Color? iconColor;
  final Color? backgroundColor;
  final int? badgeCount;
  final bool useTooltip;

  const AgyCircleButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.size = 38,
    this.iconColor,
    this.backgroundColor,
    this.badgeCount,
    this.useTooltip = true,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final button = Stack(
      clipBehavior: Clip.none,
      children: [
        Material(
          color: backgroundColor ?? p.surfaceElevated,
          shape: CircleBorder(side: BorderSide(color: p.border, width: 1)),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            customBorder: const CircleBorder(),
            child: SizedBox(
              width: size,
              height: size,
              child: Icon(icon, size: 19, color: iconColor ?? p.ink),
            ),
          ),
        ),
        if (badgeCount != null && badgeCount! > 0)
          PositionedDirectional(
            top: -2,
            end: -2,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              decoration: BoxDecoration(
                color: p.dotOrange,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                '$badgeCount',
                style: const TextStyle(
                  fontFamily: AppTypography.uiFont,
                  fontSize: 9.5,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ),
      ],
    );

    if (!useTooltip) return button;

    return Semantics(
      button: true,
      label: tooltip,
      child: Tooltip(
        message: tooltip,
        child: button,
      ),
    );
  }
}

/// Exact dual-icon capsule pill (`Filter | Settings`) from Antigravity Mobile Home top bar.
class AgyActionCapsule extends StatelessWidget {
  final Widget leading;
  final Widget trailing;

  const AgyActionCapsule({
    super.key,
    required this.leading,
    required this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Material(
      color: p.surfaceElevated,
      shape: StadiumBorder(side: BorderSide(color: p.border, width: 1)),
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        height: 38,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            leading,
            Container(width: 1, height: 18, color: p.border),
            trailing,
          ],
        ),
      ),
    );
  }
}

/// Exact grouped flat rounded surface container from Antigravity Mobile `Devices` sheet.
class AgyGroupedCard extends StatelessWidget {
  final List<Widget> children;
  final EdgeInsetsGeometry? margin;
  final Color? color;

  const AgyGroupedCard({
    super.key,
    required this.children,
    this.margin,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Padding(
      padding: margin ?? EdgeInsets.zero,
      child: Material(
        color: color ?? p.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: p.border, width: 0.9),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (int i = 0; i < children.length; i++) ...[
              children[i],
              if (i < children.length - 1)
                Divider(height: 0.75, thickness: 0.75, color: p.divider),
            ],
          ],
        ),
      ),
    );
  }
}

/// Minimal 6px status indicator dot used on rows (`Unread` / `Bookmarked` / `Completed`).
class AgyStatusDot extends StatelessWidget {
  final Color color;
  final double size;

  const AgyStatusDot({
    super.key,
    required this.color,
    this.size = 6.5,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

/// Exact two-option pill segmented toggle (`Preview | Code`) from Antigravity Mobile.
class AgySegmentedToggle<T> extends StatelessWidget {
  final T value;
  final List<(T value, String label)> items;
  final ValueChanged<T> onChanged;

  const AgySegmentedToggle({
    super.key,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      height: 36,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: p.border, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: items.map((item) {
          final selected = item.$1 == value;
          return Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onChanged(item.$1),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOutCubic,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: selected ? p.surfacePressed : Colors.transparent,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  item.$2,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: AppTypography.uiFont,
                    fontSize: 12.5,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    color: selected ? p.ink : p.inkMuted,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

/// Clean subtle section label matching Antigravity Mobile's `Unread` / `Online` / `Offline`.
class AgySectionLabel extends StatelessWidget {
  final String text;
  final String? trailing;
  final VoidCallback? onTrailingTap;

  const AgySectionLabel(
    this.text, {
    super.key,
    this.trailing,
    this.onTrailingTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 18, 4, 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontFamily: AppTypography.uiFont,
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                color: p.inkMuted,
              ),
            ),
          ),
          if (trailing != null)
            onTrailingTap != null
                ? GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: onTrailingTap,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Text(
                        trailing!,
                        style: TextStyle(
                          fontFamily: AppTypography.uiFont,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: p.accent,
                        ),
                      ),
                    ),
                  )
                : Text(
                    trailing!,
                    style: TextStyle(
                      fontFamily: AppTypography.uiFont,
                      fontSize: 12,
                      color: p.inkSubtle,
                    ),
                  ),
        ],
      ),
    );
  }
}

/// Minimal empty/loading/error state widgets in Antigravity Mobile style.
class AgyEmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  const AgyEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: p.surface,
                shape: BoxShape.circle,
                border: Border.all(color: p.border),
              ),
              child: Icon(icon, size: 22, color: p.inkMuted),
            ),
            const SizedBox(height: 14),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: AppTypography.uiFont,
                fontSize: 15.5,
                fontWeight: FontWeight.w600,
                color: p.ink,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: AppTypography.uiFont,
                fontSize: 13,
                color: p.inkMuted,
                height: 1.55,
              ),
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 18),
              FilledButton(
                onPressed: onAction,
                child: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class AgyLoadingState extends StatelessWidget {
  const AgyLoadingState({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Center(
      child: SizedBox(
        width: 24,
        height: 24,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          color: p.inkMuted,
        ),
      ),
    );
  }
}

/// Minimal geometric brand glyph ("قطر" drop mark — clean, zero AI-slop stars!).
class QatrDropMark extends StatelessWidget {
  final double size;

  const QatrDropMark({super.key, this.size = 24});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _DropMarkPainter(
          primary: p.accent,
          secondary: p.dotOrange,
        ),
      ),
    );
  }
}

class _DropMarkPainter extends CustomPainter {
  final Color primary;
  final Color secondary;

  _DropMarkPainter({required this.primary, required this.secondary});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final path = Path()
      ..moveTo(w * 0.5, h * 0.08)
      ..cubicTo(w * 0.85, h * 0.45, w * 0.86, h * 0.72, w * 0.5, h * 0.90)
      ..cubicTo(w * 0.14, h * 0.72, w * 0.15, h * 0.45, w * 0.5, h * 0.08)
      ..close();

    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [secondary, primary],
      ).createShader(Rect.fromLTWH(0, 0, w, h))
      ..style = PaintingStyle.fill;
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _DropMarkPainter oldDelegate) =>
      oldDelegate.primary != primary || oldDelegate.secondary != secondary;
}
