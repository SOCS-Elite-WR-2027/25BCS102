import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Custom-painted traditional South Indian brass Kuthuvilakku (lamp) & lotus kolam crest.
class ThiruvilaLogo extends StatelessWidget {
  final double size;
  final bool showBorder;

  const ThiruvilaLogo({
    super.key,
    this.size = 44,
    this.showBorder = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const RadialGradient(
          colors: [Color(0xFF8E2438), ThiruvilaColors.maroonDeep],
          radius: 0.9,
        ),
        border: showBorder
            ? Border.all(color: ThiruvilaColors.goldBright, width: size * 0.05)
            : null,
        boxShadow: [
          BoxShadow(
            color: ThiruvilaColors.maroonDeep.withValues(alpha: 0.35),
            blurRadius: size * 0.2,
            offset: Offset(0, size * 0.06),
          ),
        ],
      ),
      child: CustomPaint(
        painter: _LampEmblemPainter(),
      ),
    );
  }
}

class _LampEmblemPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = size.width / 2;

    // Subtle kolam lotus petals halo
    final petalPaint = Paint()
      ..color = ThiruvilaColors.goldBright.withValues(alpha: 0.22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.025;
    for (int i = 0; i < 8; i++) {
      final angle = i * (math.pi / 4);
      final px = cx + math.cos(angle) * r * 0.68;
      final py = cy + math.sin(angle) * r * 0.68;
      canvas.drawCircle(Offset(px, py), r * 0.14, petalPaint);
    }

    // Outer radiant glow behind flame
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          ThiruvilaColors.goldBright.withValues(alpha: 0.65),
          ThiruvilaColors.orange.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromCircle(center: Offset(cx, cy - r * 0.28), radius: r * 0.42));
    canvas.drawCircle(Offset(cx, cy - r * 0.28), r * 0.42, glowPaint);

    // Brass lamp body
    final goldPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [ThiruvilaColors.goldBright, ThiruvilaColors.gold, ThiruvilaColors.goldDark],
      ).createShader(Rect.fromLTWH(cx - r * 0.5, cy - r * 0.2, r, r * 0.9));

    // Oil bowl
    final bowlPath = Path()
      ..moveTo(cx - r * 0.42, cy + r * 0.02)
      ..quadraticBezierTo(cx, cy + r * 0.36, cx + r * 0.42, cy + r * 0.02)
      ..quadraticBezierTo(cx, cy + r * 0.14, cx - r * 0.42, cy + r * 0.02)
      ..close();
    canvas.drawPath(bowlPath, goldPaint);

    // Stem
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx, cy + r * 0.31), width: r * 0.13, height: r * 0.26),
        Radius.circular(r * 0.04),
      ),
      goldPaint,
    );

    // Base pedestal
    final basePath = Path()
      ..moveTo(cx - r * 0.30, cy + r * 0.48)
      ..quadraticBezierTo(cx, cy + r * 0.36, cx + r * 0.30, cy + r * 0.48)
      ..lineTo(cx + r * 0.34, cy + r * 0.54)
      ..lineTo(cx - r * 0.34, cy + r * 0.54)
      ..close();
    canvas.drawPath(basePath, goldPaint);

    // Outer flame (marigold orange)
    final outerFlame = Path()
      ..moveTo(cx, cy - r * 0.54)
      ..cubicTo(
        cx + r * 0.25,
        cy - r * 0.22,
        cx + r * 0.20,
        cy + r * 0.04,
        cx,
        cy + r * 0.06,
      )
      ..cubicTo(
        cx - r * 0.20,
        cy + r * 0.04,
        cx - r * 0.25,
        cy - r * 0.22,
        cx,
        cy - r * 0.54,
      )
      ..close();
    canvas.drawPath(outerFlame, Paint()..color = ThiruvilaColors.orange);

    // Inner bright flame (cream-gold)
    final innerFlame = Path()
      ..moveTo(cx, cy - r * 0.36)
      ..cubicTo(
        cx + r * 0.12,
        cy - r * 0.16,
        cx + r * 0.10,
        cy + r * 0.0,
        cx,
        cy + r * 0.02,
      )
      ..cubicTo(
        cx - r * 0.10,
        cy + r * 0.0,
        cx - r * 0.12,
        cy - r * 0.16,
        cx,
        cy - r * 0.36,
      )
      ..close();
    canvas.drawPath(innerFlame, Paint()..color = const Color(0xFFFFF4C2));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Combined logo emblem + THIRUVILA wordmark.
class ThiruvilaBrandHeader extends StatelessWidget {
  final double logoSize;
  final bool lightText;
  final bool showTagline;

  const ThiruvilaBrandHeader({
    super.key,
    this.logoSize = 38,
    this.lightText = true,
    this.showTagline = false,
  });

  @override
  Widget build(BuildContext context) {
    final titleColor = lightText ? ThiruvilaColors.goldBright : ThiruvilaColors.maroon;
    final subColor = lightText ? const Color(0xFFF6E3CE) : ThiruvilaColors.inkMuted;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ThiruvilaLogo(size: logoSize),
        const SizedBox(width: 10),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'THIRUVILA',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: titleColor,
                  fontSize: logoSize * 0.42,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.8,
                  height: 1.05,
                ),
              ),
              if (showTagline)
                Text(
                  'Festival & Function Planner',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: subColor,
                    fontSize: (logoSize * 0.24).clamp(10.0, 14.0),
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.2,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
