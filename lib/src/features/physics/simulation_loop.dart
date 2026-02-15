import 'package:flutter/scheduler.dart';

class SimulationLoop {
  SimulationLoop({required this.onTick}) {
    _ticker = Ticker(_onTick);
  }

  final void Function(double dt) onTick;
  late final Ticker _ticker;
  Duration _lastElapsed = Duration.zero;

  /// Starts the simulation loop.
  void start() {
    if (!_ticker.isActive) {
      _ticker.start();
      _lastElapsed = Duration.zero; 
    }
  }

  /// Stops the simulation loop.
  void stop() {
    _ticker.stop();
  }

  void _onTick(Duration elapsed) {
    if (_lastElapsed == Duration.zero) {
      _lastElapsed = elapsed;
      return;
    }

    // Calculate delta time in seconds
    final dt = (elapsed - _lastElapsed).inMicroseconds / 1000000.0;
    _lastElapsed = elapsed;

    // Cap dt to prevent huge jumps (spiral of death) if paused/lagged
    // Max step of 100ms (10fps min)
    if (dt > 0.1) return; 

    onTick(dt);
  }
  
  void dispose() {
    _ticker.dispose();
  }
}
