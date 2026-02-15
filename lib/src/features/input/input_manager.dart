import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'input_config.dart';
import 'keyboard_handler.dart';
import 'gamepad_handler.dart';
import 'touch_handler.dart';

/// Central input manager that coordinates all input sources
class InputManager {
  InputManager(this.config) {
    keyboardHandler = KeyboardHandler(config);
    gamepadHandler = GamepadHandler(config);
    touchHandler = TouchHandler();
  }

  final InputConfig config;
  late final KeyboardHandler keyboardHandler;
  late final GamepadHandler gamepadHandler;
  late final TouchHandler touchHandler;

  InputMode _currentMode = InputMode.touch;
  InputMode get currentMode => _currentMode;

  // Edge detection for buttons
  bool _lastFlapsState = false;
  bool _lastGearState = false;
  bool _lastCameraState = false;
  bool _lastPauseState = false;

  // Aggregated control values
  FlightControls get controls {
    switch (_currentMode) {
      case InputMode.keyboard:
        return FlightControls(
          pitch: keyboardHandler.pitch,
          roll: keyboardHandler.roll,
          yaw: keyboardHandler.yaw,
          throttle: keyboardHandler.throttle,
        );
      case InputMode.gamepad:
        if (!gamepadHandler.isConnected) {
          _currentMode = InputMode.touch; // Fallback
          return _getTouchControls();
        }
        return FlightControls(
          pitch: gamepadHandler.pitch,
          roll: gamepadHandler.roll,
          yaw: gamepadHandler.yaw,
          throttle: gamepadHandler.throttle,
        );
      case InputMode.touch:
        return _getTouchControls();
    }
  }

  FlightControls _getTouchControls() {
    return FlightControls(
      pitch: touchHandler.pitch,
      roll: touchHandler.roll,
      yaw: 0.0, // Touch mode doesn't have rudder
      throttle: touchHandler.throttle,
    );
  }

  /// Check if button was just pressed (rising edge)
  ButtonStates get buttons {
    bool flaps = false;
    bool gear = false;
    bool camera = false;
    bool pause = false;

    switch (_currentMode) {
      case InputMode.keyboard:
        flaps = keyboardHandler.flapsPressed && !_lastFlapsState;
        gear = keyboardHandler.gearPressed && !_lastGearState;
        camera = keyboardHandler.cameraPressed && !_lastCameraState;
        pause = keyboardHandler.pausePressed && !_lastPauseState;

        _lastFlapsState = keyboardHandler.flapsPressed;
        _lastGearState = keyboardHandler.gearPressed;
        _lastCameraState = keyboardHandler.cameraPressed;
        _lastPauseState = keyboardHandler.pausePressed;
        break;

      case InputMode.gamepad:
        flaps = gamepadHandler.flapsPressed && !_lastFlapsState;
        gear = gamepadHandler.gearPressed && !_lastGearState;
        camera = gamepadHandler.cameraPressed && !_lastCameraState;
        pause = gamepadHandler.pausePressed && !_lastPauseState;

        _lastFlapsState = gamepadHandler.flapsPressed;
        _lastGearState = gamepadHandler.gearPressed;
        _lastCameraState = gamepadHandler.cameraPressed;
        _lastPauseState = gamepadHandler.pausePressed;
        break;

      case InputMode.touch:
        flaps = touchHandler.flapsPressed && !_lastFlapsState;
        gear = touchHandler.gearPressed && !_lastGearState;
        camera = touchHandler.cameraPressed && !_lastCameraState;
        pause = touchHandler.pausePressed && !_lastPauseState;

        _lastFlapsState = touchHandler.flapsPressed;
        _lastGearState = touchHandler.gearPressed;
        _lastCameraState = touchHandler.cameraPressed;
        _lastPauseState = touchHandler.pausePressed;
        break;
    }

    return ButtonStates(
      flapsToggle: flaps,
      gearToggle: gear,
      cameraToggle: camera,
      pause: pause,
    );
  }

  /// Process keyboard event
  void handleKeyEvent(KeyEvent event) {
    _currentMode = InputMode.keyboard; // Auto-switch to keyboard mode
    keyboardHandler.handleKeyEvent(event);
  }

  /// Update throttle for keyboard (incremental control)
  void updateKeyboardThrottle(double dt, double currentThrottle) {
    if (_currentMode == InputMode.keyboard) {
      keyboardHandler.updateThrottle(dt, currentThrottle);
    }
  }

  /// Set input mode explicitly
  void setInputMode(InputMode mode) {
    _currentMode = mode;
  }

  /// Auto-detect best input mode based on connected devices
  void autoDetectInputMode() {
    if (gamepadHandler.isConnected) {
      _currentMode = InputMode.gamepad;
    } else {
      // Default to touch on mobile, keyboard on desktop
      // This can be refined with Platform checks
      _currentMode = InputMode.touch;
    }
  }

  /// Reset all inputs (useful when pausing or losing focus)
  void reset() {
    keyboardHandler.reset();
    touchHandler.reset();
  }

  void dispose() {
    gamepadHandler.dispose();
  }
}

/// Flight control values (-1 to 1, except throttle 0 to 1)
class FlightControls {
  const FlightControls({
    required this.pitch,
    required this.roll,
    required this.yaw,
    required this.throttle,
  });

  final double pitch;
  final double roll;
  final double yaw;
  final double throttle;
}

/// Button press states (edge-detected)
class ButtonStates {
  const ButtonStates({
    required this.flapsToggle,
    required this.gearToggle,
    required this.cameraToggle,
    required this.pause,
  });

  final bool flapsToggle;
  final bool gearToggle;
  final bool cameraToggle;
  final bool pause;
}

enum InputMode { keyboard, gamepad, touch }

/// Provider for input manager
final inputConfigProvider = Provider<InputConfig>((ref) => InputConfig());

final inputManagerProvider = Provider<InputManager>((ref) {
  final config = ref.watch(inputConfigProvider);
  final manager = InputManager(config);
  ref.onDispose(() => manager.dispose());
  return manager;
});
