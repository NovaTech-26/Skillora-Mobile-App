import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../theme/skillora_theme.dart';

class BrandMark extends StatelessWidget {
  final double size;

  const BrandMark({super.key, this.size = 32});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: SkilloraColors.amberPrimary,
        borderRadius: BorderRadius.circular(size * 0.26),
        boxShadow: [
          BoxShadow(
            color: SkilloraColors.amberPrimary.withValues(alpha: 0.25),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Center(
        child: CustomPaint(
          size: Size.square(size * 0.58),
          painter: _HexBrandPainter(),
        ),
      ),
    );
  }
}

class _HexBrandPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.44;
    final path = Path();
    for (var i = 0; i < 6; i++) {
      final angle = -math.pi / 2 + (i * math.pi / 3);
      final pt = Offset(
        center.dx + radius * math.cos(angle),
        center.dy + radius * math.sin(angle),
      );
      if (i == 0) {
        path.moveTo(pt.dx, pt.dy);
      } else {
        path.lineTo(pt.dx, pt.dy);
      }
    }
    path.close();

    final stroke = Paint()
      ..color = SkilloraColors.onAmber
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.6, size.width * 0.11)
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(path, stroke);

    final dot = Paint()
      ..color = SkilloraColors.onAmber
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, size.width * 0.11, dot);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class ReadinessRing extends StatelessWidget {
  final int percent;
  final double size;
  final double strokeWidth;
  final Color? textColor;
  final Color? suffixColor;

  const ReadinessRing({
    super.key,
    required this.percent,
    this.size = 64,
    this.strokeWidth = 5,
    this.textColor,
    this.suffixColor,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.skillora;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size(size, size),
            painter: _RingPainter(
              progress: percent / 100.0,
              strokeWidth: strokeWidth,
              trackColor: p.surfaceHighest,
              progressColor: SkilloraColors.amberPrimary,
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                '$percent',
                style: monoStyle(
                  context,
                  size: size * 0.27,
                  weight: FontWeight.w700,
                  color: textColor ?? p.onSurface,
                ),
              ),
              Text(
                '%',
                style: monoStyle(
                  context,
                  size: size * 0.18,
                  weight: FontWeight.w700,
                  color: suffixColor ?? p.primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double progress;
  final double strokeWidth;
  final Color trackColor;
  final Color progressColor;

  _RingPainter({
    required this.progress,
    required this.strokeWidth,
    required this.trackColor,
    required this.progressColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;
    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    final progressPaint = Paint()
      ..color = progressColor
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = strokeWidth;

    canvas.drawCircle(center, radius, trackPaint);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress.clamp(0.0, 1.0),
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.trackColor != trackColor;
}

class SafeAssetImage extends StatelessWidget {
  final String assetPath;
  final String fallbackTitle;
  final BoxFit fit;
  final double opacity;

  const SafeAssetImage({
    super.key,
    required this.assetPath,
    required this.fallbackTitle,
    this.fit = BoxFit.cover,
    this.opacity = 1.0,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.skillora;
    return Opacity(
      opacity: opacity,
      child: Image.asset(
        assetPath,
        fit: fit,
        errorBuilder: (_, _, _) => Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [p.surfaceHigh, p.surfaceContainer, p.surfaceLowest],
            ),
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const BrandMark(size: 28),
              const SizedBox(height: 8),
              Text(
                fallbackTitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: p.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SkilloraCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final Color? color;
  final Color? borderColor;
  final double borderRadius;
  final double borderWidth;

  const SkilloraCard({
    super.key,
    required this.child,
    this.padding,
    this.color,
    this.borderColor,
    this.borderRadius = 14,
    this.borderWidth = 1,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.skillora;
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? p.surfaceContainer,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: borderColor ?? p.outline,
          width: borderWidth,
        ),
      ),
      child: child,
    );
  }
}
