import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'input_config.dart';

/// Handles keyboard input for flight controls
class KeyboardHandler {
  KeyboardHandler(this.config);

  final InputConfig config;
  final Set<LogicalKeyboardKey> _pressedKeys = {};

  // Current control values (-1.0 to 1.0)
  double pitch = 0.0;
  double roll = 0.0;
  double yaw = 0.0;
  double throttle = 0.0;

  // Button states
  bool flapsPressed = false;
  bool gearPressed = false;
  bool brakesPressed = false;
  bool cameraPressed = false;
  bool pausePressed = false;

  /// Process keyboard event
  void handleKeyEvent(KeyEvent event) {
    final key = event.logicalKey;

    if (event is KeyDownEvent) {
      _pressedKeys.add(key);
    } else if (event is KeyUpEvent) {
      _pressedKeys.remove(key);
    }

    _updateControlValues();
  }

  void _updateControlValues() {
    // Pitch (elevator) - Inverted by default (W = pitch down = negative)
    double pitchInput = 0.0;
    if (_pressedKeys.contains(KeyBindings.pitchDown) ||
        _pressedKeys.contains(KeyBindings.pitchDownAlt)) {
      pitchInput -= 1.0;
    }
    if (_pressedKeys.contains(KeyBindings.pitchUp) ||
        _pressedKeys.contains(KeyBindings.pitchUpAlt)) {
      pitchInput += 1.0;
    }
    pitch =
        pitchInput * config.pitchSensitivity * (config.invertPitch ? -1 : 1);

    // Roll (ailerons)
    double rollInput = 0.0;
    if (_pressedKeys.contains(KeyBindings.rollLeft) ||
        _pressedKeys.contains(KeyBindings.rollLeftAlt)) {
      rollInput -= 1.0;
    }
    if (_pressedKeys.contains(KeyBindings.rollRight) ||
        _pressedKeys.contains(KeyBindings.rollRightAlt)) {
      rollInput += 1.0;
    }
    roll = rollInput * config.rollSensitivity * (config.invertRoll ? -1 : 1);

    // Yaw (rudder)
    double yawInput = 0.0;
    if (_pressedKeys.contains(KeyBindings.yawLeft)) {
      yawInput -= 1.0;
    }
    if (_pressedKeys.contains(KeyBindings.yawRight)) {
      yawInput += 1.0;
    }
    yaw = yawInput * config.yawSensitivity;

    // Throttle (incremental, not discrete)
    // This is handled by update method with delta time

    // Buttons (toggle on press, tracked separately to detect edges)
    flapsPressed = _pressedKeys.contains(KeyBindings.flapsToggle);
    gearPressed = _pressedKeys.contains(KeyBindings.gearToggle);
    brakesPressed = _pressedKeys.contains(KeyBindings.brakes);
    cameraPressed =
        _pressedKeys.contains(KeyBindings.cameraToggle) ||
        _pressedKeys.contains(KeyBindings.cameraToggleAlt);
    pausePressed = _pressedKeys.contains(KeyBindings.pause);
  }

  /// Update throttle based on held keys (call every frame with dt)
  void updateThrottle(double dt, double currentThrottle) {
    double throttleChange = 0.0;
    const throttleRate = 0.5; // 0 to 100% in 2 seconds

    if (_pressedKeys.contains(KeyBindings.throttleUp) ||
        _pressedKeys.contains(KeyBindings.throttleUpAlt)) {
      throttleChange += throttleRate * dt;
    }
    if (_pressedKeys.contains(KeyBindings.throttleDown) ||
        _pressedKeys.contains(KeyBindings.throttleDownAlt)) {
      throttleChange -= throttleRate * dt;
    }

    // Instant max/min
    if (_pressedKeys.contains(KeyBindings.throttleMax)) {
      throttle = 1.0;
      return;
    }
    if (_pressedKeys.contains(KeyBindings.throttleMin)) {
      throttle = 0.0;
      return;
    }

    throttle = (currentThrottle + throttleChange).clamp(0.0, 1.0);
  }

  /// Check if key is currently pressed
  bool isKeyPressed(LogicalKeyboardKey key) {
    return _pressedKeys.contains(key);
  }

  /// Clear all pressed keys (useful when focus lost)
  void reset() {
    _pressedKeys.clear();
    pitch = 0.0;
    roll = 0.0;
    yaw = 0.0;
  }
}
