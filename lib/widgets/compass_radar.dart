import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// High-legibility directional radar arrow designed for crowded Hajj sites
/// where reading detailed street maps is impractical.
class CompassRadar extends StatelessWidget {
  const CompassRadar({
    super.key,
    required this.relativeAngleDeg,
    required this.primaryColor,
    required this.borderColor,
    required this.mutedColor,
    required this.centerColor,
    this.size = 230,
  });

  final double relativeAngleDeg;
  final Color primaryColor;
  final Color borderColor;
  final Color mutedColor;
  final Color centerColor;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _CompassRadarPainter(
          relativeAngleRad: relativeAngleDeg * math.pi / 180.0,
          primaryColor: primaryColor,
          borderColor: borderColor,
          mutedColor: mutedColor,
          centerColor: centerColor,
        ),
      ),
    );
  }
}

class _CompassRadarPainter extends CustomPainter {
  _CompassRadarPainter({
    required this.relativeAngleRad,
    required this.primaryColor,
    required this.borderColor,
    required this.mutedColor,
    required this.centerColor,
  });

  final double relativeAngleRad;
  final Color primaryColor;
  final Color borderColor;
  final Color mutedColor;
  final Color centerColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.shortestSide / 2 - 8;

    final outerPaint = Paint()
      ..color = primaryColor.withValues(alpha: 0.06)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius, outerPaint);

    final ringPaint = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    canvas.drawCircle(center, radius, ringPaint);
    canvas.drawCircle(center, radius * 0.68, ringPaint);
    canvas.drawCircle(center, radius * 0.36, ringPaint);

    final accentRingPaint = Paint()
      ..color = primaryColor.withValues(alpha: 0.25)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    canvas.drawCircle(center, radius * 0.9, accentRingPaint);

    _drawLabel(canvas, 'ش', Offset(center.dx, center.dy - radius + 16));
    _drawLabel(canvas, 'ج', Offset(center.dx, center.dy + radius - 16));
    _drawLabel(canvas, 'ق', Offset(center.dx + radius - 16, center.dy));
    _drawLabel(canvas, 'غ', Offset(center.dx - radius + 16, center.dy));

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(relativeAngleRad);

    final arrowPath = Path()
      ..moveTo(0, -radius * 0.68)
      ..lineTo(18, 6)
      ..lineTo(0, -10)
      ..lineTo(-18, 6)
      ..close();

    canvas.drawPath(
      arrowPath,
      Paint()
        ..color = primaryColor
        ..style = PaintingStyle.fill,
    );

    final tailPath = Path()
      ..moveTo(0, -4)
      ..lineTo(9, 34)
      ..lineTo(0, 25)
      ..lineTo(-9, 34)
      ..close();

    canvas.drawPath(
      tailPath,
      Paint()
        ..color = mutedColor.withValues(alpha: 0.45)
        ..style = PaintingStyle.fill,
    );

    canvas.restore();

    canvas.drawCircle(center, 9, Paint()..color = centerColor);
    canvas.drawCircle(
      center,
      9,
      Paint()
        ..color = primaryColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2,
    );
  }

  void _drawLabel(Canvas canvas, String text, Offset position) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: mutedColor,
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
      ),
      textDirection: TextDirection.rtl,
    )..layout();
    painter.paint(
      canvas,
      Offset(position.dx - painter.width / 2, position.dy - painter.height / 2),
    );
  }

  @override
  bool shouldRepaint(covariant _CompassRadarPainter oldDelegate) {
    return oldDelegate.relativeAngleRad != relativeAngleRad ||
        oldDelegate.primaryColor != primaryColor ||
        oldDelegate.borderColor != borderColor;
  }
}
