import 'package:flutter/material.dart';

/// Handles touch input for virtual joystick and controls
class TouchHandler {
  // Virtual joystick state
  Offset? joystickAnchor;
  Offset? joystickPosition;
  double joystickRadius = 60.0;
  double joystickRange = 80.0;
  int? joystickPointerId;

  // Throttle slider state
  double throttleSliderValue = 0.0;
  bool throttleSliderActive = false;
  int? throttlePointerId;

  // Control outputs
  double pitch = 0.0;
  double roll = 0.0;
  double throttle = 0.0;

  // Button presses
  bool gearPressed = false;
  bool flapsPressed = false;
  bool cameraPressed = false;
  bool pausePressed = false;

  /// Handle pan start for virtual joystick
  void onJoystickPanStart(DragStartDetails details) {
    joystickAnchor = details.localPosition;
    joystickPosition = details.localPosition;
    joystickPointerId =
        0; // Web/desktop doesn't provide pointer ID in DragStartDetails
  }

  /// Handle pan update for virtual joystick
  void onJoystickPanUpdate(DragUpdateDetails details) {
    if (joystickAnchor == null) return;

    final delta = details.localPosition - joystickAnchor!;
    final distance = delta.distance;

    // Clamp to range
    if (distance > joystickRange) {
      joystickPosition = joystickAnchor! + (delta / distance) * joystickRange;
    } else {
      joystickPosition = details.localPosition;
    }

    // Calculate control values (-1 to 1)
    final normalizedDelta =
        (joystickPosition! - joystickAnchor!) / joystickRange;
    roll = normalizedDelta.dx.clamp(-1.0, 1.0);
    pitch = -normalizedDelta.dy.clamp(-1.0, 1.0); // Invert Y axis
  }

  /// Handle pan end for virtual joystick (returns to center)
  void onJoystickPanEnd(DragEndDetails details) {
    joystickAnchor = null;
    joystickPosition = null;
    joystickPointerId = null;

    // Return to neutral
    roll = 0.0;
    pitch = 0.0;
  }

  /// Handle throttle slider updates
  void onThrottleSliderChange(double value) {
    throttleSliderValue = value.clamp(0.0, 1.0);
    throttle = throttleSliderValue;
  }

  void onThrottleSliderStart() {
    throttleSliderActive = true;
  }

  void onThrottleSliderEnd() {
    throttleSliderActive = false;
  }

  /// Reset all touch inputs
  void reset() {
    joystickAnchor = null;
    joystickPosition = null;
    joystickPointerId = null;
    roll = 0.0;
    pitch = 0.0;
    throttleSliderActive = false;
  }

  /// Get visual position for joystick rendering
  Offset? getJoystickVisualPosition() {
    if (joystickAnchor == null || joystickPosition == null) return null;
    return joystickPosition! - joystickAnchor!;
  }

  /// Check if touch point is within joystick area
  bool isTouchInJoystickArea(Offset localPosition, Size screenSize) {
    // Joystick area is bottom-right corner
    final joystickCenter = Offset(
      screenSize.width - 120,
      screenSize.height - 120,
    );

    final distance = (localPosition - joystickCenter).distance;
    return distance < 120; // Touch area radius
  }

  /// Check if touch point is within throttle slider area
  bool isTouchInThrottleArea(Offset localPosition, Size screenSize) {
    // Throttle is left side vertical
    return localPosition.dx < 80 &&
        localPosition.dy > 100 &&
        localPosition.dy < screenSize.height - 100;
  }
}

/// Widget for rendering virtual joystick
class VirtualJoystick extends StatelessWidget {
  const VirtualJoystick({
    super.key,
    required this.position,
    required this.value,
    this.size = 160.0,
  });

  final Offset position;
  final Offset? value; // Null when not active
  final double size;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: position.dx - size / 2,
      bottom: position.dy - size / 2,
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: JoystickPainter(value: value, active: value != null),
        ),
      ),
    );
  }
}

class JoystickPainter extends CustomPainter {
  JoystickPainter({required this.value, required this.active});

  final Offset? value;
  final bool active;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerRadius = size.width / 2;
    final innerRadius = outerRadius * 0.4;

    // Outer circle (base)
    final outerPaint = Paint()
      ..color = active
          ? Colors.cyan.withOpacity(0.3)
          : Colors.white.withOpacity(0.2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0;
    canvas.drawCircle(center, outerRadius, outerPaint);

    // Range indicator circle
    final rangePaint = Paint()
      ..color = Colors.white.withOpacity(0.1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    canvas.drawCircle(center, outerRadius * 0.7, rangePaint);

    // Center dot
    final centerPaint = Paint()
      ..color = Colors.white.withOpacity(0.4)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, 4.0, centerPaint);

    // Stick position
    final stickOffset = value ?? Offset.zero;
    final stickPos = center + stickOffset;

    // Stick shadow
    final shadowPaint = Paint()
      ..color = Colors.black.withOpacity(0.3)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.0);
    canvas.drawCircle(stickPos + const Offset(2, 2), innerRadius, shadowPaint);

    // Stick
    final stickPaint = Paint()
      ..color = active ? Colors.cyan : Colors.white60
      ..style = PaintingStyle.fill;
    canvas.drawCircle(stickPos, innerRadius, stickPaint);

    // Stick border
    final stickBorderPaint = Paint()
      ..color = active ? Colors.cyanAccent : Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    canvas.drawCircle(stickPos, innerRadius, stickBorderPaint);
  }

  @override
  bool shouldRepaint(JoystickPainter oldDelegate) => true;
}
