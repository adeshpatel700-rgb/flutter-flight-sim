import 'package:vector_math/vector_math_64.dart';
import '../aircraft/aircraft.dart';

enum CameraMode { cockpit, chase, orbital }

class CameraSystem {
  CameraMode mode = CameraMode.chase;

  // State
  Vector3 position = Vector3(0, 5, 15);
  Vector3 target = Vector3.zero();
  Vector3 up = Vector3(0, 1, 0);

  // Settings
  Vector3 chaseOffset = Vector3(0, 3, 12);
  Vector3 cockpitOffset = Vector3(0, 0.5, -2.0); // Pilot eye position
  double orbitalDistance = 15.0;
  double orbitalAngleX = 0;
  double orbitalAngleY = 0;

  void update(Aircraft aircraft, double dt) {
    if (mode == CameraMode.chase) {
      // Smooth follow
      final desiredPos =
          aircraft.position + aircraft.orientation.rotate(chaseOffset);

      // Simple lerp for smoothness (damped spring better but lerp ok for now)
      final t = (dt * 5.0).clamp(0.0, 1.0);
      position = position + (desiredPos - position) * t;
      target = aircraft.position;

      // Up vector follows aircraft roll? Or keep horizon stable?
      // Usually chase cam keeps horizon stable but follows yaw
      up = Vector3(0, 1, 0);
    } else if (mode == CameraMode.cockpit) {
      // Hard attach
      position = aircraft.position + aircraft.orientation.rotate(cockpitOffset);
      // Look forward relative to aircraft
      target =
          aircraft.position + aircraft.orientation.rotate(Vector3(0, 0, -10));
      // Up matches aircraft
      up = aircraft.orientation.rotate(Vector3(0, 1, 0));
    }
  }

  Matrix4 getViewMatrix() {
    return makeViewMatrix(position, target, up);
  }
}
