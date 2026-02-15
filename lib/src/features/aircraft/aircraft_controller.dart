import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vector_math/vector_math_64.dart';
import '../physics/physics_world.dart';
import '../physics/simulation_loop.dart';
import '../rendering/camera_system.dart';
import 'aircraft.dart';
import 'aircraft_definition.dart';

class AircraftController {
  AircraftController(this.ref) {
    _init();
  }

  final Ref ref;
  late final PhysicsWorld world;
  late final Aircraft aircraft;
  late final SimulationLoop loop;
  final CameraSystem cameraSystem = CameraSystem();

  void _init() {
    world = PhysicsWorld();

    // Initialize with Cessna 172 config
    const config = cessna172Properties;

    // Approximate Inertia Tensor based on dimensions
    // x = width (span), y = height, z = length
    final x = config.wingspan;
    final y = config.height;
    final z = config.length;
    final m = config.mass;

    final ix = m / 12 * (y * y + z * z);
    final iy = m / 12 * (x * x + z * z);
    final iz = m / 12 * (x * x + y * y);

    final inertia = Matrix3.zero();
    inertia.setDiagonal(Vector3(ix, iy, iz));

    aircraft = Aircraft(
      mass: config.mass,
      inertiaTensor: inertia,
      wingArea: config.wingArea,
      maxThrust: config.maxThrust,
      // Start at 1000m, 60m/s
      position: Vector3(0, 1000, 0),
      velocity: Vector3(0, 0, -60),
      orientation: Quaternion.identity(),
    );

    world.addBody(aircraft);

    loop = SimulationLoop(onTick: _onTick);
    loop.start();
  }

  void _onTick(double dt) {
    world.update(dt);
    cameraSystem.update(aircraft, dt);
  }

  void dispose() {
    loop.stop();
  }

  // Input Handling
  void toggleCamera() {
    if (cameraSystem.mode == CameraMode.chase) {
      cameraSystem.mode = CameraMode.cockpit;
    } else {
      cameraSystem.mode = CameraMode.chase;
    }
  }

  void toggleGear() {
    aircraft.gear = aircraft.gear > 0.5 ? 0.0 : 1.0;
  }

  void cycleFlaps() {
    // Cycle 0 -> 0.33 -> 0.66 -> 1.0 -> 0
    aircraft.flaps += 0.34;
    if (aircraft.flaps > 1.0) aircraft.flaps = 0.0;
  }

  // Input Handling
  void setThrottle(double value) {
    aircraft.throttle = value.clamp(0.0, 1.0);
  }

  void setControlStick(double x, double y) {
    // x = roll (aileron), y = pitch (elevator)
    aircraft.aileronInput = x.clamp(-1.0, 1.0);
    aircraft.elevatorInput = y.clamp(-1.0, 1.0);
  }

  void setRudder(double value) {
    aircraft.rudderInput = value.clamp(-1.0, 1.0);
  }

  void setControlInput(double pitch, double roll, double yaw, double throttle) {
    aircraft.elevatorInput = pitch.clamp(-1.0, 1.0);
    aircraft.aileronInput = roll.clamp(-1.0, 1.0);
    aircraft.rudderInput = yaw.clamp(-1.0, 1.0);
    aircraft.throttle = throttle.clamp(0.0, 1.0);
  }
}

final aircraftControllerProvider = Provider<AircraftController>((ref) {
  return AircraftController(ref);
});
