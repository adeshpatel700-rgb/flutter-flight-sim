import 'package:flutter/material.dart';
import 'dart:math' as math;

/// Airspeed Indicator - Shows indicated airspeed in knots
class AirspeedIndicator extends StatelessWidget {
  const AirspeedIndicator({
    super.key,
    required this.airspeed, // Knots
    this.size = 180.0,
  });

  final double airspeed;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: AirspeedIndicatorPainter(airspeed: airspeed)),
    );
  }
}

class AirspeedIndicatorPainter extends CustomPainter {
  AirspeedIndicatorPainter({required this.airspeed});

  final double airspeed;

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

    // Colored arcs (V-speeds for Cessna 172)
    // Vs0 (stall, flaps down): 40 knots
    // Vs (stall, clean): 48 knots
    // Vno (max structural cruise): 129 knots
    // Vne (never exceed): 163 knots

    // White arc: Flaps operating range (40-85 knots)
    _drawArc(
      canvas,
      center,
      radius - 25,
      20,
      40,
      85,
      Colors.white.withOpacity(0.3),
    );

    // Green arc: Normal operating range (48-129 knots)
    _drawArc(
      canvas,
      center,
      radius - 25,
      20,
      48,
      129,
      Colors.green.withOpacity(0.3),
    );

    // Yellow arc: Caution range (129-163 knots)
    _drawArc(
      canvas,
      center,
      radius - 25,
      20,
      129,
      163,
      Colors.yellow.withOpacity(0.3),
    );

    // Red line: Vne (163 knots)
    _drawRadialMark(
      canvas,
      center,
      radius - 30,
      15,
      163,
      Colors.red,
      strokeWidth: 4.0,
    );

    // Speed markings (every 10 knots)
    final markPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 2.0;

    final textStyle = const TextStyle(
      color: Colors.white,
      fontSize: 12,
      fontWeight: FontWeight.bold,
    );

    for (int speed = 0; speed <= 200; speed += 10) {
      final angle = _speedToAngle(speed.toDouble());
      final isLarge = speed % 20 == 0;
      final startRadius = radius - (isLarge ? 25 : 20);
      final endRadius = radius - 15;

      final start = _polarToCartesian(center, startRadius, angle);
      final end = _polarToCartesian(center, endRadius, angle);

      canvas.drawLine(start, end, markPaint);

      // Draw numbers at major marks
      if (isLarge && speed <= 180) {
        final textPainter = TextPainter(
          text: TextSpan(text: '$speed', style: textStyle),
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
    }

    // Draw needle
    final needleAngle = _speedToAngle(airspeed);
    final needlePaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 4.0
      ..strokeCap = StrokeCap.round;

    final needleEnd = _polarToCartesian(center, radius - 30, needleAngle);
    final needleBase = _polarToCartesian(center, -15, needleAngle);

    canvas.drawLine(needleBase, needleEnd, needlePaint);

    // Center hub
    canvas.drawCircle(center, 10, Paint()..color = Colors.grey[800]!);
    canvas.drawCircle(center, 8, Paint()..color = Colors.black);

    // Bezel
    final bezelPaint = Paint()
      ..color = Colors.grey[700]!
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6.0;
    canvas.drawCircle(center, radius - 3, bezelPaint);

    // Label
    final labelPainter = TextPainter(
      text: const TextSpan(
        text: 'AIRSPEED\nKNOTS',
        style: TextStyle(color: Colors.white70, fontSize: 10, height: 1.2),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout();
    labelPainter.paint(
      canvas,
      Offset(center.dx - labelPainter.width / 2, center.dy + 30),
    );
  }

  double _speedToAngle(double speed) {
    // Map 0-200 knots to 225 degrees arc (from -135° to +90°)
    final normalizedSpeed = speed.clamp(0.0, 200.0) / 200.0;
    return (-135 + normalizedSpeed * 225) * math.pi / 180;
  }

  void _drawArc(
    Canvas canvas,
    Offset center,
    double radius,
    double width,
    double startSpeed,
    double endSpeed,
    Color color,
  ) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width;

    final startAngle = _speedToAngle(startSpeed);
    final endAngle = _speedToAngle(endSpeed);
    final sweepAngle = endAngle - startAngle;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle,
      false,
      paint,
    );
  }

  void _drawRadialMark(
    Canvas canvas,
    Offset center,
    double startRadius,
    double length,
    double speed,
    Color color, {
    double strokeWidth = 2.0,
  }) {
    final angle = _speedToAngle(speed);
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth;

    final start = _polarToCartesian(center, startRadius, angle);
    final end = _polarToCartesian(center, startRadius + length, angle);

    canvas.drawLine(start, end, paint);
  }

  Offset _polarToCartesian(Offset center, double radius, double angle) {
    return Offset(
      center.dx + radius * math.cos(angle),
      center.dy + radius * math.sin(angle),
    );
  }

  @override
  bool shouldRepaint(AirspeedIndicatorPainter oldDelegate) {
    return airspeed != oldDelegate.airspeed;
  }
}
