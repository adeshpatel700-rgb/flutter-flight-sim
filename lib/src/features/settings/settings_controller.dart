import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Settings controller with persistence
class SettingsController extends ChangeNotifier {
  SettingsController() {
    _loadSettings();
  }

  GameSettings _settings = GameSettings.defaultSettings();
  GameSettings get settings => _settings;

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();

    _settings = GameSettings(
      masterVolume: prefs.getDouble('masterVolume') ?? 1.0,
      engineVolume: prefs.getDouble('engineVolume') ?? 0.8,
      effectsVolume: prefs.getDouble('effectsVolume') ?? 1.0,
      ambientVolume: prefs.getDouble('ambientVolume') ?? 0.5,
      pitchSensitivity: prefs.getDouble('pitchSensitivity') ?? 1.0,
      rollSensitivity: prefs.getDouble('rollSensitivity') ?? 1.0,
      yawSensitivity: prefs.getDouble('yawSensitivity') ?? 0.8,
      invertPitch: prefs.getBool('invertPitch') ?? false,
      invertRoll: prefs.getBool('invertRoll') ?? false,
      cameraFOV: prefs.getDouble('cameraFOV') ?? 60.0,
      cameraSmoothness: prefs.getDouble('cameraSmoothness') ?? 5.0,
      showAdvancedHUD: prefs.getBool('showAdvancedHUD') ?? true,
      showInstruments: prefs.getBool('showInstruments') ?? true,
      graphicsQuality:
          GraphicsQuality.values[prefs.getInt('graphicsQuality') ??
              GraphicsQuality.high.index],
    );
    notifyListeners();
  }

  Future<void> _saveSettings() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setDouble('masterVolume', _settings.masterVolume);
    await prefs.setDouble('engineVolume', _settings.engineVolume);
    await prefs.setDouble('effectsVolume', _settings.effectsVolume);
    await prefs.setDouble('ambientVolume', _settings.ambientVolume);
    await prefs.setDouble('pitchSensitivity', _settings.pitchSensitivity);
    await prefs.setDouble('rollSensitivity', _settings.rollSensitivity);
    await prefs.setDouble('yawSensitivity', _settings.yawSensitivity);
    await prefs.setBool('invertPitch', _settings.invertPitch);
    await prefs.setBool('invertRoll', _settings.invertRoll);
    await prefs.setDouble('cameraFOV', _settings.cameraFOV);
    await prefs.setDouble('cameraSmoothness', _settings.cameraSmoothness);
    await prefs.setBool('showAdvancedHUD', _settings.showAdvancedHUD);
    await prefs.setBool('showInstruments', _settings.showInstruments);
    await prefs.setInt('graphicsQuality', _settings.graphicsQuality.index);
  }

  void setMasterVolume(double value) {
    _settings = _settings.copyWith(masterVolume: value.clamp(0.0, 1.0));
    notifyListeners();
    _saveSettings();
  }

  void setEngineVolume(double value) {
    _settings = _settings.copyWith(engineVolume: value.clamp(0.0, 1.0));
    notifyListeners();
    _saveSettings();
  }

  void setEffectsVolume(double value) {
    _settings = _settings.copyWith(effectsVolume: value.clamp(0.0, 1.0));
    notifyListeners();
    _saveSettings();
  }

  void setAmbientVolume(double value) {
    _settings = _settings.copyWith(ambientVolume: value.clamp(0.0, 1.0));
    notifyListeners();
    _saveSettings();
  }

  void setPitchSensitivity(double value) {
    _settings = _settings.copyWith(pitchSensitivity: value.clamp(0.1, 2.0));
    notifyListeners();
    _saveSettings();
  }

  void setRollSensitivity(double value) {
    _settings = _settings.copyWith(rollSensitivity: value.clamp(0.1, 2.0));
    notifyListeners();
    _saveSettings();
  }

  void setYawSensitivity(double value) {
    _settings = _settings.copyWith(yawSensitivity: value.clamp(0.1, 2.0));
    notifyListeners();
    _saveSettings();
  }

  void toggleInvertPitch() {
    _settings = _settings.copyWith(invertPitch: !_settings.invertPitch);
    notifyListeners();
    _saveSettings();
  }

  void toggleInvertRoll() {
    _settings = _settings.copyWith(invertRoll: !_settings.invertRoll);
    notifyListeners();
    _saveSettings();
  }

  void setCameraFOV(double value) {
    _settings = _settings.copyWith(cameraFOV: value.clamp(40.0, 120.0));
    notifyListeners();
    _saveSettings();
  }

  void setCameraSmoothness(double value) {
    _settings = _settings.copyWith(cameraSmoothness: value.clamp(1.0, 10.0));
    notifyListeners();
    _saveSettings();
  }

  void toggleAdvancedHUD() {
    _settings = _settings.copyWith(showAdvancedHUD: !_settings.showAdvancedHUD);
    notifyListeners();
    _saveSettings();
  }

  void toggleInstruments() {
    _settings = _settings.copyWith(showInstruments: !_settings.showInstruments);
    notifyListeners();
    _saveSettings();
  }

  void setGraphicsQuality(GraphicsQuality quality) {
    _settings = _settings.copyWith(graphicsQuality: quality);
    notifyListeners();
    _saveSettings();
  }

  void resetToDefaults() {
    _settings = GameSettings.defaultSettings();
    notifyListeners();
    _saveSettings();
  }
}

class GameSettings {
  const GameSettings({
    required this.masterVolume,
    required this.engineVolume,
    required this.effectsVolume,
    required this.ambientVolume,
    required this.pitchSensitivity,
    required this.rollSensitivity,
    required this.yawSensitivity,
    required this.invertPitch,
    required this.invertRoll,
    required this.cameraFOV,
    required this.cameraSmoothness,
    required this.showAdvancedHUD,
    required this.showInstruments,
    required this.graphicsQuality,
  });

  final double masterVolume; // 0.0 to 1.0
  final double engineVolume;
  final double effectsVolume;
  final double ambientVolume;
  final double pitchSensitivity; // 0.1 to 2.0
  final double rollSensitivity;
  final double yawSensitivity;
  final bool invertPitch;
  final bool invertRoll;
  final double cameraFOV; // 40 to 120 degrees
  final double cameraSmoothness; // 1 to 10
  final bool showAdvancedHUD;
  final bool showInstruments;
  final GraphicsQuality graphicsQuality;

  factory GameSettings.defaultSettings() {
    return const GameSettings(
      masterVolume: 1.0,
      engineVolume: 0.8,
      effectsVolume: 1.0,
      ambientVolume: 0.5,
      pitchSensitivity: 1.0,
      rollSensitivity: 1.0,
      yawSensitivity: 0.8,
      invertPitch: false,
      invertRoll: false,
      cameraFOV: 60.0,
      cameraSmoothness: 5.0,
      showAdvancedHUD: true,
      showInstruments: true,
      graphicsQuality: GraphicsQuality.high,
    );
  }

  GameSettings copyWith({
    double? masterVolume,
    double? engineVolume,
    double? effectsVolume,
    double? ambientVolume,
    double? pitchSensitivity,
    double? rollSensitivity,
    double? yawSensitivity,
    bool? invertPitch,
    bool? invertRoll,
    double? cameraFOV,
    double? cameraSmoothness,
    bool? showAdvancedHUD,
    bool? showInstruments,
    GraphicsQuality? graphicsQuality,
  }) {
    return GameSettings(
      masterVolume: masterVolume ?? this.masterVolume,
      engineVolume: engineVolume ?? this.engineVolume,
      effectsVolume: effectsVolume ?? this.effectsVolume,
      ambientVolume: ambientVolume ?? this.ambientVolume,
      pitchSensitivity: pitchSensitivity ?? this.pitchSensitivity,
      rollSensitivity: rollSensitivity ?? this.rollSensitivity,
      yawSensitivity: yawSensitivity ?? this.yawSensitivity,
      invertPitch: invertPitch ?? this.invertPitch,
      invertRoll: invertRoll ?? this.invertRoll,
      cameraFOV: cameraFOV ?? this.cameraFOV,
      cameraSmoothness: cameraSmoothness ?? this.cameraSmoothness,
      showAdvancedHUD: showAdvancedHUD ?? this.showAdvancedHUD,
      showInstruments: showInstruments ?? this.showInstruments,
      graphicsQuality: graphicsQuality ?? this.graphicsQuality,
    );
  }
}

enum GraphicsQuality {
  low, // Minimal shadows, low poly terrain, simplified aircraft model
  medium, // Some shadows, medium poly terrain, full aircraft model
  high, // Full effects, high poly, shadows, better terrain
}

final settingsControllerProvider = Provider<SettingsController>((ref) {
  return SettingsController();
});
