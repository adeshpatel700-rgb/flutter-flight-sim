import 'input_config.dart';

/// Handles gamepad/joystick input for flight controls
/// NOTE: Gamepad support requires platform-specific implementation
/// This is a stub that can be extended with native platform channels
class GamepadHandler {
  GamepadHandler(this.config);

  final InputConfig config;
  String? _connectedGamepadId;

  // Control mode
  GamepadMode mode = GamepadMode.standard;

  // Current control values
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

  bool get isConnected => false; // Always false for now

  void dispose() {
    // Cleanup if needed
  }
}

enum GamepadMode {
  standard, // Left stick = pitch/roll, triggers = throttle
  flightStick, // Left stick = pitch/roll, right stick Y = throttle
}
