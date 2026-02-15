import 'package:flutter/services.dart';

/// Configuration for input sensitivity and dead zones
class InputConfig {
  InputConfig({
    this.pitchSensitivity = 1.0,
    this.rollSensitivity = 1.0,
    this.yawSensitivity = 0.8,
    this.throttleSensitivity = 1.0,
    this.stickDeadZone = 0.05,
    this.rudderDeadZone = 0.1,
    this.gamepadDeadZone = 0.15,
    this.invertPitch = false,
    this.invertRoll = false,
  });

  final double pitchSensitivity; // 0.1 to 2.0
  final double rollSensitivity; // 0.1 to 2.0
  final double yawSensitivity; // 0.1 to 2.0
  final double throttleSensitivity; // 0.1 to 2.0
  final double stickDeadZone; // 0.0 to 0.3
  final double rudderDeadZone; // 0.0 to 0.3
  final double gamepadDeadZone; // 0.0 to 0.5
  final bool invertPitch;
  final bool invertRoll;

  InputConfig copyWith({
    double? pitchSensitivity,
    double? rollSensitivity,
    double? yawSensitivity,
    double? throttleSensitivity,
    double? stickDeadZone,
    double? rudderDeadZone,
    double? gamepadDeadZone,
    bool? invertPitch,
    bool? invertRoll,
  }) {
    return InputConfig(
      pitchSensitivity: pitchSensitivity ?? this.pitchSensitivity,
      rollSensitivity: rollSensitivity ?? this.rollSensitivity,
      yawSensitivity: yawSensitivity ?? this.yawSensitivity,
      throttleSensitivity: throttleSensitivity ?? this.throttleSensitivity,
      stickDeadZone: stickDeadZone ?? this.stickDeadZone,
      rudderDeadZone: rudderDeadZone ?? this.rudderDeadZone,
      gamepadDeadZone: gamepadDeadZone ?? this.gamepadDeadZone,
      invertPitch: invertPitch ?? this.invertPitch,
      invertRoll: invertRoll ?? this.invertRoll,
    );
  }

  /// Apply dead zone to input value
  static double applyDeadZone(double value, double deadZone) {
    final absValue = value.abs();
    if (absValue < deadZone) return 0.0;

    // Linear scaling after dead zone
    final scaled = (absValue - deadZone) / (1.0 - deadZone);
    return value.sign * scaled;
  }
}

/// Key bindings for keyboard controls
class KeyBindings {
  // Pitch (elevator)
  static const pitchUp = LogicalKeyboardKey.keyS;
  static const pitchDown = LogicalKeyboardKey.keyW;
  static const pitchUpAlt = LogicalKeyboardKey.arrowDown;
  static const pitchDownAlt = LogicalKeyboardKey.arrowUp;

  // Roll (ailerons)
  static const rollLeft = LogicalKeyboardKey.keyA;
  static const rollRight = LogicalKeyboardKey.keyD;
  static const rollLeftAlt = LogicalKeyboardKey.arrowLeft;
  static const rollRightAlt = LogicalKeyboardKey.arrowRight;

  // Yaw (rudder)
  static const yawLeft = LogicalKeyboardKey.keyQ;
  static const yawRight = LogicalKeyboardKey.keyE;

  // Throttle
  static const throttleUp = LogicalKeyboardKey.shiftLeft;
  static const throttleUpAlt = LogicalKeyboardKey.shiftRight;
  static const throttleDown = LogicalKeyboardKey.controlLeft;
  static const throttleDownAlt = LogicalKeyboardKey.controlRight;
  static const throttleMax = LogicalKeyboardKey.keyZ;
  static const throttleMin = LogicalKeyboardKey.keyX;

  // Other controls
  static const flapsToggle = LogicalKeyboardKey.keyF;
  static const gearToggle = LogicalKeyboardKey.keyG;
  static const brakes = LogicalKeyboardKey.space;
  static const cameraToggle = LogicalKeyboardKey.keyC;
  static const cameraToggleAlt = LogicalKeyboardKey.keyV;
  static const pause = LogicalKeyboardKey.escape;

  // View controls
  static const viewReset = LogicalKeyboardKey.keyR;
  static const viewZoomIn = LogicalKeyboardKey.equal;
  static const viewZoomOut = LogicalKeyboardKey.minus;
}
