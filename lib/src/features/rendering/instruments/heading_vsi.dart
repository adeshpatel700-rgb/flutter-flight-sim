import 'package:flutter/material.dart';
import 'dart:math' as math;

/// Heading Indicator (Directional Gyro) - Shows aircraft heading
class HeadingIndicator extends StatelessWidget {
  const HeadingIndicator({
    super.key,
    required this.heading, // Radians (0 = North, clockwise)
    this.size = 180.0,
  });

  final double heading;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: HeadingIndicatorPainter(heading: heading)),
    );
  }
}

class HeadingIndicatorPainter extends CustomPainter {
  HeadingIndicatorPainter({required this.heading});

  final double heading;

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

    canvas.save();
    canvas.translate(center.dx, center.dy);

    // Rotate compass card opposite to heading
    final headingDegrees = heading * 180 / math.pi;
    canvas.rotate(-heading);

    // Draw compass card
    final cardRadius = radius - 20;

    // Cardinal directions
    final cardinals = ['N', 'E', 'S', 'W'];
    final textStyle = const TextStyle(
      color: Colors.white,
      fontSize: 18,
      fontWeight: FontWeight.bold,
    );

    for (int i = 0; i < 4; i++) {
      final angle = i * math.pi / 2;
      final pos = Offset(
        math.sin(angle) * (cardRadius - 20),
        -math.cos(angle) * (cardRadius - 20),
      );

      final textPainter = TextPainter(
        text: TextSpan(text: cardinals[i], style: textStyle),
        textDirection: TextDirection.ltr,
      )..layout();

      textPainter.paint(
        canvas,
        Offset(pos.dx - textPainter.width / 2, pos.dy - textPainter.height / 2),
      );
    }

    // Degree markings
    final markPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 2.0;

    final smallTextStyle = const TextStyle(color: Colors.white, fontSize: 12);

    for (int deg = 0; deg < 360; deg += 10) {
      final angle = deg * math.pi / 180;
      final isLarge = deg % 30 == 0;
      final startRadius = cardRadius - (isLarge ? 15 : 10);
      final endRadius = cardRadius;

      final start = Offset(
        math.sin(angle) * startRadius,
        -math.cos(angle) * startRadius,
      );
      final end = Offset(
        math.sin(angle) * endRadius,
        -math.cos(angle) * endRadius,
      );

      canvas.drawLine(start, end, markPaint);

      // Draw numbers every 30 degrees (except cardinals)
      if (isLarge && deg % 90 != 0) {
        final textPainter = TextPainter(
          text: TextSpan(text: '${deg ~/ 10}', style: smallTextStyle),
          textDirection: TextDirection.ltr,
        )..layout();

        final textPos = Offset(
          math.sin(angle) * (cardRadius - 30),
          -math.cos(angle) * (cardRadius - 30),
        );

        textPainter.paint(
          canvas,
          Offset(
            textPos.dx - textPainter.width / 2,
            textPos.dy - textPainter.height / 2,
          ),
        );
      }
    }

    canvas.restore();

    // Fixed heading bug (aircraft symbol at top)
    final bugPath = Path()
      ..moveTo(center.dx, center.dy - radius + 15)
      ..lineTo(center.dx - 12, center.dy - radius + 30)
      ..lineTo(center.dx + 12, center.dy - radius + 30)
      ..close();

    canvas.drawPath(bugPath, Paint()..color = Colors.yellow);
    canvas.drawPath(
      bugPath,
      Paint()
        ..color = Colors.yellow
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );

    // Center hub
    canvas.drawCircle(center, 15, Paint()..color = Colors.grey[800]!);
    canvas.drawCircle(center, 12, Paint()..color = Colors.black);

    // Digital heading display
    final headingText = TextPainter(
      text: TextSpan(
        text: '${(headingDegrees % 360).toInt().toString().padLeft(3, '0')}°',
        style: const TextStyle(
          color: Colors.cyan,
          fontSize: 14,
          fontWeight: FontWeight.bold,
          fontFamily: 'monospace',
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    headingText.paint(
      canvas,
      Offset(
        center.dx - headingText.width / 2,
        center.dy - headingText.height / 2,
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
        text: 'HEADING',
        style: TextStyle(color: Colors.white70, fontSize: 10),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    labelPainter.paint(
      canvas,
      Offset(center.dx - labelPainter.width / 2, center.dy + radius * 0.6),
    );
  }

  @override
  bool shouldRepaint(HeadingIndicatorPainter oldDelegate) {
    return heading != oldDelegate.heading;
  }
}

/// Vertical Speed Indicator - Shows climb/descent rate
class VerticalSpeedIndicator extends StatelessWidget {
  const VerticalSpeedIndicator({
    super.key,
    required this.verticalSpeed, // Feet per minute
    this.size = 180.0,
  });

  final double verticalSpeed;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: VerticalSpeedIndicatorPainter(verticalSpeed: verticalSpeed),
      ),
    );
  }
}

class VerticalSpeedIndicatorPainter extends CustomPainter {
  VerticalSpeedIndicatorPainter({required this.verticalSpeed});

  final double verticalSpeed;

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

    // Markings (±2000 fpm range)
    final markPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 2.0;

    final textStyle = const TextStyle(
      color: Colors.white,
      fontSize: 11,
      fontWeight: FontWeight.bold,
    );

    // VSI is typically marked: 0, ±500, ±1000, ±2000
    final marks = [2000, 1000, 500, 0, -500, -1000, -2000];

    for (int i = 0; i < marks.length; i++) {
      final vsi = marks[i];
      final angle = _vsiToAngle(vsi.toDouble());
      final startRadius = radius - 20;
      final endRadius = radius - 10;

      final start = _polarToCartesian(center, startRadius, angle);
      final end = _polarToCartesian(center, endRadius, angle);

      canvas.drawLine(start, end, markPaint);

      // Numbers
      final label = vsi == 0 ? '0' : '${vsi.abs() ~/ 100}';
      final textPainter = TextPainter(
        text: TextSpan(text: label, style: textStyle),
        textDirection: TextDirection.ltr,
      )..layout();

      final textPos = _polarToCartesian(center, radius - 35, angle);
      textPainter.paint(
        canvas,
        Offset(
          textPos.dx - textPainter.width / 2,
          textPos.dy - textPainter.height / 2,
        ),
      );
    }

    // Draw needle
    final needleAngle = _vsiToAngle(verticalSpeed.clamp(-2000, 2000));
    final needlePaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round;

    final needleEnd = _polarToCartesian(center, radius - 25, needleAngle);
    canvas.drawLine(center, needleEnd, needlePaint);

    // Center hub
    canvas.drawCircle(center, 8, Paint()..color = Colors.grey[800]!);
    canvas.drawCircle(center, 6, Paint()..color = Colors.black);

    // Bezel
    final bezelPaint = Paint()
      ..color = Colors.grey[700]!
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6.0;
    canvas.drawCircle(center, radius - 3, bezelPaint);

    // Label
    final labelPainter = TextPainter(
      text: const TextSpan(
        text: 'VERTICAL\nSPEED',
        style: TextStyle(color: Colors.white70, fontSize: 9, height: 1.2),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout();
    labelPainter.paint(
      canvas,
      Offset(center.dx - labelPainter.width / 2, center.dy + 35),
    );
  }

  double _vsiToAngle(double vsi) {
    // Map ±2000 fpm to semicircular arc (-90° to +90° from bottom)
    final normalized = (vsi / 2000.0).clamp(-1.0, 1.0);
    return (90 - normalized * 90) * math.pi / 180; // Bottom = 90°, Top = -90°
  }

  Offset _polarToCartesian(Offset center, double radius, double angle) {
    return Offset(
      center.dx + radius * math.cos(angle),
      center.dy + radius * math.sin(angle),
    );
  }

  @override
  bool shouldRepaint(VerticalSpeedIndicatorPainter oldDelegate) {
    return verticalSpeed != oldDelegate.verticalSpeed;
  }
}
