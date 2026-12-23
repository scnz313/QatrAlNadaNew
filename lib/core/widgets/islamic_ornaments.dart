import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../design/app_colors.dart';
import '../design/app_typography.dart';

/// Crisp geometric eight-point star (Rub el Hizb inspired) painted as pure vector.
class GeometricRosette extends StatelessWidget {
  final double size;
  final Color color;
  final double strokeWidth;
  final bool filled;

  const GeometricRosette({
    super.key,
    this.size = 20,
    required this.color,
    this.strokeWidth = 1.2,
    this.filled = false,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _RosettePainter(
        color: color,
        strokeWidth: strokeWidth,
        filled: filled,
      ),
    );
  }
}

class _RosettePainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final bool filled;

  _RosettePainter({
    required this.color,
    required this.strokeWidth,
    required this.filled,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final side = size.shortestSide * 0.62;
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = filled ? PaintingStyle.fill : PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.miter;

    final rect = Rect.fromCenter(center: Offset(cx, cy), width: side, height: side);
    canvas.drawRect(rect, paint);

    canvas.save();
    canvas.translate(cx, cy);
    canvas.rotate(math.pi / 4);
    canvas.drawRect(
      Rect.fromCenter(center: Offset.zero, width: side, height: side),
      paint,
    );
    canvas.restore();

    if (!filled) {
      final dotPaint = Paint()
        ..color = color
        ..style = PaintingStyle.fill;
      canvas.drawCircle(Offset(cx, cy), size.shortestSide * 0.085, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _RosettePainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.filled != filled;
  }
}

/// Editorial horizontal divider with flanking hairlines and a central rosette.
class OrnamentalRule extends StatelessWidget {
  final Color? color;
  final double rosetteSize;
  final EdgeInsetsGeometry padding;

  const OrnamentalRule({
    super.key,
    this.color,
    this.rosetteSize = 14,
    this.padding = const EdgeInsets.symmetric(vertical: 14),
  });

  @override
  Widget build(BuildContext context) {
    final c = color ?? context.palette.brassAccent.withValues(alpha: 0.65);
    return Padding(
      padding: padding,
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 0.8,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [c.withValues(alpha: 0), c],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: GeometricRosette(size: rosetteSize, color: c, strokeWidth: 1),
          ),
          Expanded(
            child: Container(
              height: 0.8,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [c, c.withValues(alpha: 0)],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Subtle deterministic cotton-rag paper speckle backdrop for reading comfort.
class PaperTextureBackground extends StatelessWidget {
  final Widget child;
  final bool enabled;

  const PaperTextureBackground({
    super.key,
    required this.child,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    if (!enabled) return ColoredBox(color: p.canvas, child: child);

    return DecoratedBox(
      decoration: BoxDecoration(color: p.canvas),
      child: CustomPaint(
        painter: _PaperGrainPainter(color: p.paperGrain),
        child: child,
      ),
    );
  }
}

class _PaperGrainPainter extends CustomPainter {
  final Color color;

  _PaperGrainPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    const step = 28.0;
    final rand = math.Random(761); // Ibn Hisham's year (761 AH)
    for (double y = 0; y < size.height; y += step) {
      for (double x = 0; x < size.width; x += step) {
        final dx = rand.nextDouble() * step;
        final dy = rand.nextDouble() * step;
        final r = 0.55 + rand.nextDouble() * 0.7;
        canvas.drawCircle(Offset(x + dx, y + dy), r, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _PaperGrainPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Framed calligraphic book crest inspired by historic Bulaq Press title pages.
class QatrHeroBanner extends StatelessWidget {
  final String subtitle;
  final Widget? bottomContent;
  final VoidCallback? onTapBookInfo;

  const QatrHeroBanner({
    super.key,
    required this.subtitle,
    this.bottomContent,
    this.onTapBookInfo,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: [p.heroStart, p.heroEnd],
          ),
          border: Border.all(
            color: p.brassAccent.withValues(alpha: 0.42),
            width: 1,
          ),
          borderRadius: BorderRadius.circular(22),
        ),
        child: Stack(
          children: [
            // Subtle large corner geometric watermark
            Positioned(
              left: -34,
              top: -34,
              child: GeometricRosette(
                size: 164,
                color: p.brassAccent.withValues(alpha: 0.14),
                strokeWidth: 1.4,
              ),
            ),
            Positioned(
              right: -28,
              bottom: -28,
              child: GeometricRosette(
                size: 112,
                color: p.heroInk.withValues(alpha: 0.06),
                strokeWidth: 1,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 22, 22, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: p.brassAccent.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: p.brassAccent.withValues(alpha: 0.45),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            GeometricRosette(
                              size: 10,
                              color: p.heroMuted,
                              strokeWidth: 1,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'مِن أُمَّهاتِ كُتُبِ النَّحْو',
                              style: TextStyle(
                                fontFamily: AppTypography.uiFont,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: p.heroInk,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (onTapBookInfo != null)
                        IconButton(
                          onPressed: onTapBookInfo,
                          tooltip: 'عن الكتاب والمؤلف',
                          style: IconButton.styleFrom(
                            backgroundColor: p.heroInk.withValues(alpha: 0.1),
                            foregroundColor: p.heroInk,
                          ),
                          icon: const Icon(Icons.info_outline_rounded, size: 19),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'شَرحُ قَطْرِ النَّدَى',
                    style: AppTypography.displayTitle(
                      fontSize: 34,
                      color: p.heroInk,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'وَبَلِّ الصَّدَى',
                    style: AppTypography.displayTitle(
                      fontSize: 26,
                      color: p.heroMuted,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontFamily: AppTypography.classicReadingFont,
                      fontSize: 16.5,
                      color: p.heroInk.withValues(alpha: 0.88),
                      height: 1.5,
                    ),
                  ),
                  if (bottomContent != null) ...[
                    const SizedBox(height: 18),
                    bottomContent!,
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Theme-adaptive circular calligraphic emblem inspired by Mamluk title medallions.
class QatrMedallion extends StatelessWidget {
  final double size;

  const QatrMedallion({super.key, this.size = 118});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [p.heroStart, p.heroEnd],
        ),
        border: Border.all(
          color: p.brassAccent.withValues(alpha: 0.8),
          width: 1.8,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: p.brassAccent.withValues(alpha: 0.45),
              width: 1,
            ),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              GeometricRosette(
                size: size * 0.78,
                color: p.brassAccent.withValues(alpha: 0.16),
                strokeWidth: 1.2,
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'شَرحُ',
                    style: TextStyle(
                      fontFamily: AppTypography.classicReadingFont,
                      fontSize: size * 0.125,
                      color: p.heroMuted,
                      height: 1.1,
                    ),
                  ),
                  Text(
                    'قَطْرِ النَّدَى',
                    style: AppTypography.displayTitle(
                      fontSize: size * 0.195,
                      color: p.heroInk,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'ابن هشام',
                    style: TextStyle(
                      fontFamily: AppTypography.classicReadingFont,
                      fontSize: size * 0.115,
                      color: p.heroMuted,
                      height: 1.1,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Subtle numbered geometric diamond/rosette badge used in chapter lists and parts.
class ChapterIndexBadge extends StatelessWidget {
  final String label;
  final bool isActive;
  final bool isRead;
  final double size;

  const ChapterIndexBadge({
    super.key,
    required this.label,
    this.isActive = false,
    this.isRead = false,
    this.size = 38,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final bg = isActive
        ? p.dewInk
        : isRead
            ? p.dewWash
            : p.surfaceSunken;
    final fg = isActive
        ? p.onDewInk
        : isRead
            ? p.dewInk
            : p.inkMuted;
    final border = isActive
        ? p.dewInk
        : isRead
            ? p.dewInk.withValues(alpha: 0.35)
            : p.hairline;

    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: border, width: 1),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: AppTypography.uiFont,
          fontSize: label.length > 2 ? 12 : 13.5,
          fontWeight: FontWeight.w700,
          color: fg,
        ),
      ),
    );
  }
}
