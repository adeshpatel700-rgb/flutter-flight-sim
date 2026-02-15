import 'package:flutter/material.dart';
import 'dart:math' as math;

/// Attitude Indicator (Artificial Horizon)
/// Shows pitch and roll attitude relative to horizon
class AttitudeIndicator extends StatelessWidget {
  const AttitudeIndicator({
    super.key,
    required this.pitch, // Radians
    required this.roll, // Radians
    this.size = 200.0,
  });

  final double pitch;
  final double roll;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: AttitudeIndicatorPainter(pitch: pitch, roll: roll),
      ),
    );
  }
}

class AttitudeIndicatorPainter extends CustomPainter {
  AttitudeIndicatorPainter({required this.pitch, required this.roll});

  final double pitch;
  final double roll;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // Clip to circular instrument
    canvas.clipPath(
      Path()..addOval(Rect.fromCircle(center: center, radius: radius)),
    );

    // Save canvas state
    canvas.save();

    // Translate to center and apply roll rotation
    canvas.translate(center.dx, center.dy);
    canvas.rotate(roll);

    // Calculate pitch offset (pixels per degree)
    final pixelsPerDegree = radius / 45.0; // 45 degrees = full radius
    final pitchOffset = (pitch * 180 / math.pi) * pixelsPerDegree;

    // Draw sky (top half)
    final skyPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [const Color(0xFF0066CC), const Color(0xFF0099FF)],
      ).createShader(Rect.fromLTRB(-radius, -radius * 2, radius, 0));
    canvas.drawRect(
      Rect.fromLTRB(-radius * 2, -radius * 2, radius * 2, pitchOffset),
      skyPaint,
    );

    // Draw ground (bottom half)
    final groundPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [const Color(0xFF8B4513), const Color(0xFF654321)],
      ).createShader(Rect.fromLTRB(-radius, 0, radius, radius * 2));
    canvas.drawRect(
      Rect.fromLTRB(-radius * 2, pitchOffset, radius * 2, radius * 2),
      groundPaint,
    );

    // Draw horizon line
    final horizonPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 3.0
      ..style = PaintingStyle.stroke;
    canvas.drawLine(
      Offset(-radius * 1.5, pitchOffset),
      Offset(radius * 1.5, pitchOffset),
      horizonPaint,
    );

    // Draw pitch ladder (every 10 degrees)
    final ladderPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 2.0;

    for (int angle = -90; angle <= 90; angle += 10) {
      if (angle == 0) continue; // Skip horizon line

      final y = pitchOffset - (angle * pixelsPerDegree);
      final lineLength = angle % 20 == 0 ? 40.0 : 30.0;

      // Only draw if visible
      if ((y - pitchOffset).abs() < radius * 1.2) {
        canvas.drawLine(
          Offset(-lineLength / 2, y),
          Offset(lineLength / 2, y),
          ladderPaint,
        );

        // Draw angle text
        if (angle % 20 == 0) {
          final textPainter = TextPainter(
            text: TextSpan(
              text: '${angle.abs()}',
              style: const TextStyle(color: Colors.white, fontSize: 12),
            ),
            textDirection: TextDirection.ltr,
          )..layout();

          textPainter.paint(canvas, Offset(-lineLength / 2 - 20, y - 6));
          textPainter.paint(canvas, Offset(lineLength / 2 + 10, y - 6));
        }
      }
    }

    // Restore canvas
    canvas.restore();

    // Draw fixed aircraft symbol (center reference)
    final symbolPaint = Paint()
      ..color = Colors.yellow
      ..strokeWidth = 4.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    // Wings
    canvas.drawLine(
      Offset(center.dx - 60, center.dy),
      Offset(center.dx - 20, center.dy),
      symbolPaint,
    );
    canvas.drawLine(
      Offset(center.dx + 20, center.dy),
      Offset(center.dx + 60, center.dy),
      symbolPaint,
    );

    // Center dot
    canvas.drawCircle(center, 5, Paint()..color = Colors.yellow);

    // Draw outer bezel
    final bezelPaint = Paint()
      ..color = Colors.grey[800]!
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8.0;
    canvas.drawCircle(center, radius, bezelPaint);

    // Bank angle marks
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-roll);

    final bankMarkPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 2.0;

    for (int angle in [-60, -45, -30, -20, -10, 0, 10, 20, 30, 45, 60]) {
      final radians = angle * math.pi / 180;
      final startRadius = radius - 15;
      final endRadius = angle % 30 == 0 ? radius - 25 : radius - 20;

      canvas.drawLine(
        Offset(
          math.sin(radians) * startRadius,
          -math.cos(radians) * startRadius,
        ),
        Offset(math.sin(radians) * endRadius, -math.cos(radians) * endRadius),
        bankMarkPaint,
      );
    }

    // Bank angle pointer (triangle)
    final pointerPath = Path()
      ..moveTo(0, -radius + 10)
      ..lineTo(-8, -radius + 20)
      ..lineTo(8, -radius + 20)
      ..close();
    canvas.drawPath(pointerPath, Paint()..color = Colors.yellow);

    canvas.restore();
  }

  @override
  bool shouldRepaint(AttitudeIndicatorPainter oldDelegate) {
    return pitch != oldDelegate.pitch || roll != oldDelegate.roll;
  }
}
