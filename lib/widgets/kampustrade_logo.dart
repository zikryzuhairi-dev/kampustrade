import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';

/// Original KampusTrade vector brand mark:
/// - Circular two-arrow exchange ring (Lagoon Teal + Sunlit Marigold)
/// - University graduation mortarboard cap with marigold tassel
/// - Centered geometric peer-to-peer handshake
class KampusTradeLogo extends StatelessWidget {
  final double size;
  final bool showCard;
  final double? borderRadius;
  final Color? backgroundColor;
  final bool showBorder;
  final List<BoxShadow>? boxShadow;

  const KampusTradeLogo({
    super.key,
    this.size = 72,
    this.showCard = true,
    this.borderRadius,
    this.backgroundColor,
    this.showBorder = false,
    this.boxShadow,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = backgroundColor ?? Colors.white;
    final radius = borderRadius ?? (size * 0.25);

    final painterWidget = CustomPaint(
      size: Size.square(showCard ? size * 0.84 : size),
      painter: KampusTradeLogoPainter(
        surfaceCutoutColor: bg,
      ),
    );

    if (!showCard) {
      return SizedBox.square(
        dimension: size,
        child: Center(child: painterWidget),
      );
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(radius),
        border: showBorder
            ? Border.all(
                color: isDark ? AppColors.darkBorder : AppColors.borderSubtle,
                width: 1,
              )
            : null,
        boxShadow: boxShadow,
      ),
      alignment: Alignment.center,
      child: painterWidget,
    );
  }
}

/// Pure vector CustomPainter used both in-app and to generate Android/Web PNG icons.
// AI-assisted: Google Antigravity, see AI Log #5
class KampusTradeLogoPainter extends CustomPainter {
  final Color surfaceCutoutColor;
  final bool paintBackdrop;

  const KampusTradeLogoPainter({
    this.surfaceCutoutColor = Colors.white,
    this.paintBackdrop = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final s = math.min(size.width, size.height);
    final ox = (size.width - s) / 2;
    final oy = (size.height - s) / 2;

    if (paintBackdrop) {
      canvas.drawRect(
        Offset.zero & size,
        Paint()..color = surfaceCutoutColor,
      );
    }

    canvas.save();
    canvas.translate(ox, oy);

    final cx = s * 0.50;
    final cy = s * 0.50;

    final tealPaint = Paint()
      ..color = AppColors.lagoonTeal
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final seafoamPaint = Paint()
      ..color = const Color(0xFF2EA7B2)
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final inkPaint = Paint()
      ..color = AppColors.textPrimary
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final marigoldPaint = Paint()
      ..color = AppColors.popMarigold
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final cutoutStroke = Paint()
      ..color = surfaceCutoutColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.022
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;

    // 1. Two Opposing Circular Exchange Arrows (Trade Loop)
    final rOut = s * 0.415;
    final rIn = s * 0.315;
    final rMid = (rOut + rIn) * 0.5;

    // Top Arrow (Fresh Lagoon Teal): starts near 3 o'clock, sweeps over top to 9:30 arrowhead
    _drawCurvedArrow(
      canvas: canvas,
      cx: cx,
      cy: cy,
      rIn: rIn,
      rOut: rOut,
      rMid: rMid,
      tailAngle: -0.10,
      headBaseAngle: -2.62,
      headTipAngle: -2.96,
      wingOut: s * 0.056,
      wingIn: s * 0.036,
      paint: tealPaint,
    );

    // Bottom Arrow (Sunlit Marigold): starts near 9 o'clock, sweeps under bottom to 3:30 arrowhead
    _drawCurvedArrow(
      canvas: canvas,
      cx: cx,
      cy: cy,
      rIn: rIn,
      rOut: rOut,
      rMid: rMid,
      tailAngle: math.pi - 0.10,
      headBaseAngle: math.pi - 2.62,
      headTipAngle: math.pi - 2.96,
      wingOut: s * 0.056,
      wingIn: s * 0.036,
      paint: marigoldPaint,
    );

    // 2. Minimalist University Graduation Mortarboard Cap (Campus Identity)
    final capCenterY = s * 0.335;
    final capTopPath = Path()
      ..moveTo(cx, capCenterY - s * 0.052)
      ..lineTo(cx + s * 0.138, capCenterY)
      ..lineTo(cx, capCenterY + s * 0.052)
      ..lineTo(cx - s * 0.138, capCenterY)
      ..close();

    // Cap skull base underneath diamond
    final capBasePath = Path()
      ..moveTo(cx - s * 0.074, capCenterY + s * 0.032)
      ..lineTo(cx - s * 0.074, capCenterY + s * 0.072)
      ..quadraticBezierTo(
        cx,
        capCenterY + s * 0.098,
        cx + s * 0.074,
        capCenterY + s * 0.072,
      )
      ..lineTo(cx + s * 0.074, capCenterY + s * 0.032)
      ..close();

    canvas.drawPath(capBasePath, tealPaint);
    canvas.drawPath(capTopPath, inkPaint);

    // Marigold Tassel cord & drop bead on right corner of mortarboard
    final tasselStroke = Paint()
      ..color = AppColors.popMarigold
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.017
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;
    final tasselX = cx + s * 0.118;
    canvas.drawLine(
      Offset(tasselX, capCenterY + s * 0.010),
      Offset(tasselX, capCenterY + s * 0.080),
      tasselStroke,
    );
    canvas.drawCircle(
      Offset(tasselX, capCenterY + s * 0.086),
      s * 0.017,
      marigoldPaint,
    );

    // 3. Geometric Peer-to-Peer Student Handshake (Center Trusted Trade)
    final hy = s * 0.565;

    // Left Cuff (Lagoon Teal)
    canvas.save();
    canvas.translate(cx - s * 0.195, hy - s * 0.028);
    canvas.rotate(0.28);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset.zero,
          width: s * 0.044,
          height: s * 0.132,
        ),
        Radius.circular(s * 0.012),
      ),
      tealPaint,
    );
    canvas.restore();

    // Right Cuff (Seafoam Teal)
    canvas.save();
    canvas.translate(cx + s * 0.195, hy - s * 0.028);
    canvas.rotate(-0.28);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset.zero,
          width: s * 0.044,
          height: s * 0.132,
        ),
        Radius.circular(s * 0.012),
      ),
      seafoamPaint,
    );
    canvas.restore();

    // Back Right Palm & Fingers (Seafoam Teal)
    final rightHandPath = Path()
      ..moveTo(cx + s * 0.156, hy - s * 0.072)
      ..lineTo(cx + s * 0.036, hy - s * 0.090)
      ..quadraticBezierTo(
        cx - s * 0.018,
        hy - s * 0.092,
        cx - s * 0.052,
        hy - s * 0.052,
      )
      ..lineTo(cx - s * 0.082, hy - s * 0.018)
      ..quadraticBezierTo(
        cx - s * 0.098,
        hy + s * 0.008,
        cx - s * 0.070,
        hy + s * 0.022,
      )
      ..quadraticBezierTo(
        cx - s * 0.046,
        hy + s * 0.032,
        cx - s * 0.018,
        hy + s * 0.008,
      )
      ..lineTo(cx + s * 0.012, hy - s * 0.014)
      ..lineTo(cx + s * 0.130, hy + s * 0.054)
      ..lineTo(cx + s * 0.166, hy + s * 0.018)
      ..close();

    // Front Left Palm & Clasping Body (Fresh Lagoon Teal)
    final leftHandPath = Path()
      ..moveTo(cx - s * 0.156, hy - s * 0.068)
      ..lineTo(cx - s * 0.036, hy - s * 0.078)
      ..lineTo(cx + s * 0.118, hy + s * 0.034)
      ..quadraticBezierTo(
        cx + s * 0.140,
        hy + s * 0.054,
        cx + s * 0.116,
        hy + s * 0.076,
      )
      ..quadraticBezierTo(
        cx + s * 0.092,
        hy + s * 0.096,
        cx + s * 0.066,
        hy + s * 0.084,
      )
      ..quadraticBezierTo(
        cx + s * 0.044,
        hy + s * 0.114,
        cx + s * 0.014,
        hy + s * 0.100,
      )
      ..lineTo(cx - s * 0.144, hy + s * 0.018)
      ..close();

    canvas.drawPath(leftHandPath, tealPaint);
    // Crisp white negative-space divider between clasping hands
    canvas.drawPath(rightHandPath, cutoutStroke);
    canvas.drawPath(rightHandPath, seafoamPaint);

    // Three rounded interlocking lower fingers on bottom-left (Seafoam Teal w/ crisp cutout)
    for (var i = 0; i < 3; i++) {
      final fx = cx - s * 0.102 + (i * s * 0.042);
      final fy = hy + s * 0.036 + (i * s * 0.028);
      canvas.save();
      canvas.translate(fx, fy);
      canvas.rotate(0.62);
      final fingerRect = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset.zero,
          width: s * 0.034,
          height: s * 0.058,
        ),
        Radius.circular(s * 0.017),
      );
      canvas.drawRRect(fingerRect, cutoutStroke);
      canvas.drawRRect(fingerRect, seafoamPaint);
      canvas.restore();
    }

    canvas.restore();
  }

  void _drawCurvedArrow({
    required Canvas canvas,
    required double cx,
    required double cy,
    required double rIn,
    required double rOut,
    required double rMid,
    required double tailAngle,
    required double headBaseAngle,
    required double headTipAngle,
    required double wingOut,
    required double wingIn,
    required Paint paint,
  }) {
    final outerRect = Rect.fromCircle(center: Offset(cx, cy), radius: rOut);
    final innerRect = Rect.fromCircle(center: Offset(cx, cy), radius: rIn);

    final sweep = headBaseAngle - tailAngle;
    final tipX = cx + rMid * math.cos(headTipAngle);
    final tipY = cy + rMid * math.sin(headTipAngle);
    final outerWingX = cx + (rOut + wingOut) * math.cos(headBaseAngle);
    final outerWingY = cy + (rOut + wingOut) * math.sin(headBaseAngle);
    final innerWingX = cx + (rIn - wingIn) * math.cos(headBaseAngle);
    final innerWingY = cy + (rIn - wingIn) * math.sin(headBaseAngle);

    final path = Path()
      ..moveTo(
        cx + rOut * math.cos(tailAngle),
        cy + rOut * math.sin(tailAngle),
      )
      ..arcTo(outerRect, tailAngle, sweep, false)
      ..lineTo(outerWingX, outerWingY)
      ..lineTo(tipX, tipY)
      ..lineTo(innerWingX, innerWingY)
      ..lineTo(
        cx + rIn * math.cos(headBaseAngle),
        cy + rIn * math.sin(headBaseAngle),
      )
      ..arcTo(innerRect, headBaseAngle, -sweep, false)
      ..close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant KampusTradeLogoPainter oldDelegate) {
    return oldDelegate.surfaceCutoutColor != surfaceCutoutColor ||
        oldDelegate.paintBackdrop != paintBackdrop;
  }
}
