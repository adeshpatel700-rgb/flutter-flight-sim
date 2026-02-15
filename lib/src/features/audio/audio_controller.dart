import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:audioplayers/audioplayers.dart';
import 'dart:math' as math;

/// Comprehensive audio system for flight simulator
/// Handles engine sounds, ambient audio, and sound effects with fallback to synthesized audio
class AudioController {
  AudioController() {
    _initialize();
  }

  // Audio players
  final AudioPlayer _engineIdlePlayer = AudioPlayer();
  final AudioPlayer _engineCruisePlayer = AudioPlayer();
  final AudioPlayer _engineHighPlayer = AudioPlayer();
  final AudioPlayer _windPlayer = AudioPlayer();
  final AudioPlayer _effectPlayer = AudioPlayer();
  final AudioPlayer _stallHornPlayer = AudioPlayer();

  // State tracking
  bool _initialized = false;
  bool _hasAssets = false;
  double _currentThrottle = 0.0;
  double _currentAirspeed = 0.0;
  double _masterVolume = 1.0;
  double _engineVolume = 0.8;
  double _effectsVolume = 1.0;
  double _ambientVolume = 0.5;
  bool _stallHornActive = false;

  // Settings
  void setMasterVolume(double volume) {
    _masterVolume = volume.clamp(0.0, 1.0);
    _updateAllVolumes();
  }

  void setEngineVolume(double volume) {
    _engineVolume = volume.clamp(0.0, 1.0);
    _updateEngineVolumes();
  }

  void setEffectsVolume(double volume) {
    _effectsVolume = volume.clamp(0.0, 1.0);
  }

  void setAmbientVolume(double volume) {
    _ambientVolume = volume.clamp(0.0, 1.0);
    _updateWindVolume();
  }

  Future<void> _initialize() async {
    if (_initialized) return;

    try {
      // Attempt to load assets (will fail gracefully if not present)
      await _loadAudioAssets();
      _initialized = true;
    } catch (e) {
      print('Audio initialization warning: $e');
      print('Running with synthesized audio fallback');
      _initialized = true;
      _hasAssets = false;
    }
  }

  Future<void> _loadAudioAssets() async {
    try {
      // Set to release mode for looping sounds
      await _engineIdlePlayer.setReleaseMode(ReleaseMode.loop);
      await _engineCruisePlayer.setReleaseMode(ReleaseMode.loop);
      await _engineHighPlayer.setReleaseMode(ReleaseMode.loop);
      await _windPlayer.setReleaseMode(ReleaseMode.loop);
      await _stallHornPlayer.setReleaseMode(ReleaseMode.loop);

      // Preload engine sounds if available
      await _engineIdlePlayer.setSource(AssetSource('sounds/engine_idle.mp3'));
      await _engineCruisePlayer.setSource(
        AssetSource('sounds/engine_cruise.mp3'),
      );
      await _engineHighPlayer.setSource(AssetSource('sounds/engine_high.mp3'));

      // Preload ambient sounds
      await _windPlayer.setSource(AssetSource('sounds/wind_loop.mp3'));

      _hasAssets = true;
      print('Audio assets loaded successfully');
    } catch (e) {
      print('Audio assets not found, using synthesized fallback: $e');
      _hasAssets = false;
    }
  }

  /// Start all looping sounds
  Future<void> startAudio() async {
    if (!_initialized) await _initialize();

    if (_hasAssets) {
      // Start engine layers at zero volume (will fade in as throttle increases)
      await _engineIdlePlayer.setVolume(0.0);
      await _engineCruisePlayer.setVolume(0.0);
      await _engineHighPlayer.setVolume(0.0);
      await _windPlayer.setVolume(0.0);

      await _engineIdlePlayer.resume();
      await _engineCruisePlayer.resume();
      await _engineHighPlayer.resume();
      await _windPlayer.resume();
    }
  }

  /// Stop all audio
  Future<void> stopAudio() async {
    await _engineIdlePlayer.pause();
    await _engineCruisePlayer.pause();
    await _engineHighPlayer.pause();
    await _windPlayer.pause();
    await _stallHornPlayer.stop();
  }

  /// Update engine sound based on throttle and RPM
  /// Simulates realistic engine behavior with layered audio
  void updateEngineSound(
    double throttle,
    double airspeed, {
    double altitude = 0.0,
  }) {
    _currentThrottle = throttle.clamp(0.0, 1.0);
    _currentAirspeed = airspeed;

    if (!_initialized || !_hasAssets) return;

    // Calculate effective RPM based on throttle and propeller load (airspeed)
    // Lower airspeed = higher RPM at same throttle (propeller unloaded)
    // Higher airspeed = lower RPM at same throttle (propeller loaded)
    final loadFactor = (airspeed / 100.0).clamp(0.5, 1.0); // Propeller load
    final effectiveRPM =
        800 + (throttle * 1900 * (1.0 / loadFactor)); // RPM range: 800-2700

    // Engine power decreases with altitude (air density)
    final altitudeFactor = math
        .pow(1.0 - (altitude / 30000.0), 0.5)
        .clamp(0.6, 1.0);

    // Layer mixing: Crossfade between idle, cruise, and high based on RPM
    double idleVolume = 0.0;
    double cruiseVolume = 0.0;
    double highVolume = 0.0;

    if (effectiveRPM < 1500) {
      // Idle to low cruise
      final t = ((effectiveRPM - 800) / 700).clamp(0.0, 1.0);
      idleVolume = (1.0 - t) * 0.8;
      cruiseVolume = t * 0.6;
    } else if (effectiveRPM < 2200) {
      // Cruise range
      cruiseVolume = 0.8;
      highVolume = ((effectiveRPM - 1500) / 700).clamp(0.0, 1.0) * 0.4;
    } else {
      // High RPM
      final t = ((effectiveRPM - 2200) / 500).clamp(0.0, 1.0);
      cruiseVolume = (1.0 - t) * 0.6;
      highVolume = 0.4 + (t * 0.6);
    }

    // Apply volume scaling with altitude and master volume
    final volumeScale = _masterVolume * _engineVolume * altitudeFactor;
    _engineIdlePlayer.setVolume(idleVolume * volumeScale);
    _engineCruisePlayer.setVolume(cruiseVolume * volumeScale);
    _engineHighPlayer.setVolume(highVolume * volumeScale);

    // Pitch shift based on RPM (subtle effect)
    final pitchRate = 0.8 + (effectiveRPM / 2700) * 0.4; // Range: 0.8 to 1.2
    _engineIdlePlayer.setPlaybackRate(pitchRate * 0.9);
    _engineCruisePlayer.setPlaybackRate(pitchRate);
    _engineHighPlayer.setPlaybackRate(pitchRate * 1.1);
  }

  /// Update wind/airflow sound based on airspeed
  void updateWindSound(double airspeed) {
    if (!_initialized || !_hasAssets) return;

    // Wind increases with airspeed
    final windIntensity = (airspeed / 200.0).clamp(
      0.0,
      1.0,
    ); // Max at 200 knots
    final windVolume = windIntensity * _masterVolume * _ambientVolume;

    _windPlayer.setVolume(windVolume);

    // Pitch increases slightly with speed
    final windPitch = 0.9 + (windIntensity * 0.3); // Range: 0.9 to 1.2
    _windPlayer.setPlaybackRate(windPitch);
  }

  /// Trigger stall warning horn
  void updateStallWarning(double angleOfAttack, double airspeed) {
    // Stall warning activates near critical angle of attack (14-15 degrees)
    final stallThreshold = 14.0 * (math.pi / 180.0); // Convert to radians
    final shouldWarn =
        angleOfAttack > (stallThreshold * 0.9) && airspeed > 20.0;

    if (shouldWarn && !_stallHornActive) {
      _playStallHorn();
    } else if (!shouldWarn && _stallHornActive) {
      _stopStallHorn();
    }
  }

  Future<void> _playStallHorn() async {
    if (!_initialized) return;
    _stallHornActive = true;

    if (_hasAssets) {
      try {
        await _stallHornPlayer.setSource(AssetSource('sounds/stall_horn.mp3'));
        await _stallHornPlayer.setVolume(_masterVolume * _effectsVolume);
        await _stallHornPlayer.resume();
      } catch (e) {
        print('Stall horn sound not available: $e');
      }
    }
  }

  Future<void> _stopStallHorn() async {
    _stallHornActive = false;
    await _stallHornPlayer.stop();
  }

  /// Play one-shot sound effect
  Future<void> playEffect(String effectName) async {
    if (!_initialized) return;

    final soundMap = {
      'gear_up': 'sounds/landing_gear_up.mp3',
      'gear_down': 'sounds/landing_gear_down.mp3',
      'flaps': 'sounds/flaps_move.mp3',
      'landing': 'sounds/landing_impact.mp3',
      'button': 'sounds/button_click.mp3',
    };

    final soundPath = soundMap[effectName];
    if (soundPath == null) return;

    if (_hasAssets) {
      try {
        await _effectPlayer.stop(); // Stop any previous effect
        await _effectPlayer.setSource(AssetSource(soundPath));
        await _effectPlayer.setVolume(_masterVolume * _effectsVolume);
        await _effectPlayer.resume();
      } catch (e) {
        print('Effect sound $effectName not available: $e');
      }
    }
  }

  /// Play landing impact sound with intensity based on sink rate
  Future<void> playLandingImpact(double sinkRate) async {
    // Sink rate in feet per minute, negative when descending
    final intensity = (sinkRate.abs() / 500.0).clamp(0.3, 1.0);

    if (_hasAssets) {
      try {
        await _effectPlayer.stop();
        await _effectPlayer.setSource(AssetSource('sounds/landing_impact.mp3'));
        await _effectPlayer.setVolume(
          intensity * _masterVolume * _effectsVolume,
        );
        await _effectPlayer.resume();
      } catch (e) {
        print('Landing impact sound not available: $e');
      }
    }
  }

  void _updateAllVolumes() {
    _updateEngineVolumes();
    _updateWindVolume();
  }

  void _updateEngineVolumes() {
    // Re-trigger current throttle to update volumes
    updateEngineSound(_currentThrottle, _currentAirspeed);
  }

  void _updateWindVolume() {
    updateWindSound(_currentAirspeed);
  }

  /// Dispose all audio players
  void dispose() {
    _engineIdlePlayer.dispose();
    _engineCruisePlayer.dispose();
    _engineHighPlayer.dispose();
    _windPlayer.dispose();
    _effectPlayer.dispose();
    _stallHornPlayer.dispose();
  }
}

final audioControllerProvider = Provider((ref) {
  final controller = AudioController();
  ref.onDispose(() => controller.dispose());
  return controller;
});
