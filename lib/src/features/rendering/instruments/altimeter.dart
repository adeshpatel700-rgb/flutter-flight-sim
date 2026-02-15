import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'dart:math' as math;

/// Altimeter - Shows altitude in feet with multiple hands
class Altimeter extends StatelessWidget {
  const Altimeter({
    super.key,
    required this.altitude, // Feet
    this.size = 180.0,
  });

  final double altitude;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: AltimeterPainter(altitude: altitude)),
    );
  }
}

class AltimeterPainter extends CustomPainter {
  AltimeterPainter({required this.altitude});

  final double altitude;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // Background
    final bgPaint = Paint()
      ..shader = RadialGradient(
        colors: [Colors.grey[900]!, Colors.black],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, bgPaint);

    // Altitude markings (0-10,000 feet in 1000 ft increments)
    final markPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 2.0;

    final textStyle = const TextStyle(
      color: Colors.white,
      fontSize: 14,
      fontWeight: FontWeight.bold,
    );

    for (int alt = 0; alt <= 10; alt++) {
      final angle = (alt / 10.0) * 2 * math.pi - math.pi / 2; // Start at top
      final startRadius = radius - 25;
      final endRadius = radius - 15;

      final start = _polarToCartesian(center, startRadius, angle);
      final end = _polarToCartesian(center, endRadius, angle);

      canvas.drawLine(start, end, markPaint);

      // Numbers
      final textPainter = TextPainter(
        text: TextSpan(text: '$alt', style: textStyle),
        textDirection: TextDirection.ltr,
      )..layout();

      final textPos = _polarToCartesian(center, radius - 40, angle);
      textPainter.paint(
        canvas,
        Offset(
          textPos.dx - textPainter.width / 2,
          textPos.dy - textPainter.height / 2,
        ),
      );
    }

    // Minor marks (every 500 feet)
    for (double alt = 0; alt < 10; alt += 0.5) {
      if (alt % 1.0 == 0) continue; // Skip major marks

      final angle = (alt / 10.0) * 2 * math.pi - math.pi / 2;
      final startRadius = radius - 20;
      final endRadius = radius - 15;

      final start = _polarToCartesian(center, startRadius, angle);
      final end = _polarToCartesian(center, endRadius, angle);

      canvas.drawLine(start, end, markPaint);
    }

    // Calculate hand positions
    final alt100 = altitude / 100.0; // 100-foot hand
    final alt1000 = altitude / 1000.0; // 1000-foot hand
    final alt10000 = altitude / 10000.0; // 10000-foot hand

    // Draw 10,000-foot hand (shortest, thickest)
    _drawHand(
      canvas,
      center,
      alt10000,
      radius * 0.3,
      Colors.white,
      strokeWidth: 6.0,
    );

    // Draw 1,000-foot hand (medium)
    _drawHand(
      canvas,
      center,
      alt1000,
      radius * 0.5,
      Colors.white,
      strokeWidth: 5.0,
    );

    // Draw 100-foot hand (longest, thinnest)
    _drawHand(
      canvas,
      center,
      alt100,
      radius * 0.7,
      Colors.white,
      strokeWidth: 3.0,
    );

    // Center hub
    canvas.drawCircle(center, 12, Paint()..color = Colors.grey[800]!);
    canvas.drawCircle(center, 10, Paint()..color = Colors.black);

    // Digital readout window (shows exact altitude)
    final windowRect = Rect.fromCenter(
      center: Offset(center.dx, center.dy + radius * 0.6),
      width: 80,
      height: 24,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(windowRect, const Radius.circular(4)),
      Paint()..color = Colors.black,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(windowRect, const Radius.circular(4)),
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );

    final altText = TextPainter(
      text: TextSpan(
        text: '${altitude.toInt()}',
        style: const TextStyle(
          color: Colors.greenAccent,
          fontSize: 14,
          fontWeight: FontWeight.bold,
          fontFamily: 'monospace',
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    altText.paint(
      canvas,
      Offset(
        windowRect.center.dx - altText.width / 2,
        windowRect.center.dy - altText.height / 2,
      ),
    );

    // Bezel
    final bezelPaint = Paint()
      ..color = Colors.grey[700]!
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6.0;
    canvas.drawCircle(center, radius - 3, bezelPaint);

    // Label
    final labelPainter = TextPainter(
      text: const TextSpan(
        text: 'ALTIMETER\nFEET x 100',
        style: TextStyle(color: Colors.white70, fontSize: 9, height: 1.2),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout();
    labelPainter.paint(
      canvas,
      Offset(center.dx - labelPainter.width / 2, center.dy - radius * 0.5),
    );
  }

  void _drawHand(
    Canvas canvas,
    Offset center,
    double value,
    double length,
    Color color, {
    double strokeWidth = 3.0,
  }) {
    // Normalize value to 0-1 and convert to angle (0 at top, clockwise)
    final normalizedValue = value % 1.0;
    final angle = normalizedValue * 2 * math.pi - math.pi / 2;

    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final end = _polarToCartesian(center, length, angle);
    final base = _polarToCartesian(center, -strokeWidth * 2, angle);

    canvas.drawLine(base, end, paint);
  }

  Offset _polarToCartesian(Offset center, double radius, double angle) {
    return Offset(
      center.dx + radius * math.cos(angle),
      center.dy + radius * math.sin(angle),
    );
  }

  @override
  bool shouldRepaint(AltimeterPainter oldDelegate) {
    return altitude != oldDelegate.altitude;
  }
}
