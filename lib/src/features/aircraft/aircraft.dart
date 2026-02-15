import 'package:vector_math/vector_math_64.dart';
import 'dart:math' as math;
import '../physics/rigid_body.dart';
import '../physics/aerodynamics.dart';

class Aircraft extends RigidBody {
  Aircraft({
    required super.mass,
    required super.inertiaTensor,
    required this.wingArea,
    required this.maxThrust,
    super.position,
    super.velocity,
    super.orientation,
    super.angularVelocity,
  });

  final double wingArea;
  final double maxThrust;

  // Control Inputs (-1.0 to 1.0)
  double throttle = 0.0; // 0.0 to 1.0
  double elevatorInput = 0.0; // Pitch
  double aileronInput = 0.0; // Roll
  double rudderInput = 0.0; // Yaw
  double flaps = 0.0; // 0.0 to 1.0
  double gear = 0.0; // 0.0 (up) to 1.0 (down)

  // Instrumentation State
  double alpha = 0.0; // Angle of attack
  double airspeed = 0.0;
  double altitude = 0.0;

  @override
  void update(double dt) {
    altitude = position.y;
    final airDensity = Aerodynamics.calculateAirDensity(altitude);

    final speedSq = velocity.length2;
    airspeed = math.sqrt(speedSq);

    if (airspeed > 0.1) {
      final velocityNormalized = velocity / airspeed;

      // Coordinate System:
      // Body Forward: -Z
      // Body Up: +Y
      // Body Right: +X

      final forward = orientation.rotate(Vector3(0, 0, -1));
      final right = orientation.rotate(Vector3(1, 0, 0));
      final up = orientation.rotate(Vector3(0, 1, 0)); // Local up

      // Calculate Alpha (Angle of Attack)
      // Project velocity onto the aircraft's symmetry plane (Y-Z plane)
      // The angle between velocity and the forward vector.
      // Simply: dot product.

      // For a more accurate alpha, we transform world velocity into local velocity.
      final worldToLocal = Matrix3.copy(orientation.asRotationMatrix())
        ..invert();
      final localVelocity = worldToLocal.transformed(velocity);

      // Alpha = atan2(-v_local.y, v_local.z) roughly?
      // Standard definition: angle between chord line and relative wind.
      // In local frame: atan2(-vy, -vz).
      // If flying straight forward (-z), vy=0, vz=-speed. atan2(0, speed) = 0.
      alpha = math.atan2(-localVelocity.y, -localVelocity.z);

      // Sideslip (Beta) - calculated but not currently used
      // final beta = math.asin(localVelocity.x / airspeed);

      // --- Aerodynamic Forces ---

      // Lift
      // Lift acts perpendicular to Velocity vector and Wings/Right vector.
      // Lift Direction = (Velocity x Right).normalized?
      // Actually Lift is usually 'Up' in the wind frame, but perpendicular to flow.
      // Cross product of Right wing vector and Velocity gives lift direction vector.
      Vector3 liftDir = right.cross(velocityNormalized).normalized();
      // Ensure it points 'up' generally
      if (liftDir.dot(up) < 0) liftDir.negate();

      final cl = Aerodynamics.calculateLiftCoefficient(alpha, flapAngle: flaps);
      final listForce = Aerodynamics.calculateLift(
        airDensity,
        speedSq,
        wingArea,
        cl,
        liftDir,
      );
      addForce(listForce);

      // Drag
      final cd = Aerodynamics.calculateDragCoefficient(
        alpha,
        flapAngle: flaps,
        gearFactor: gear,
      );
      final dragForce = Aerodynamics.calculateDrag(
        airDensity,
        speedSq,
        wingArea,
        cd,
        velocityNormalized,
      );
      addForce(dragForce);

      // --- Control Torques (Simplified) ---
      // We apply torque based on inputs and dynamic pressure (q = 0.5 * rho * v^2)
      final q = 0.5 * airDensity * speedSq;

      // Torque = q * Area * Length * Coefficient
      // We'll use simple scaling factors for now.

      final pitchTorque =
          right * (elevatorInput * q * 5.0); // 5.0 is arbitrary efficient
      final rollTorque = forward * (-aileronInput * q * 4.0);
      final yawTorque =
          up * (-rudderInput * q * 2.0); // Rudder also induces roll usually

      addTorque(pitchTorque);
      addTorque(rollTorque);
      addTorque(yawTorque);

      // Stabilization / Damping (Angular Drag)
      // Torque opposing angular velocity
      final damping =
          angularVelocity * (-q * 20.0); // Damping scales with dynamic pressure
      addTorque(damping);
    }

    // --- Engine Thrust ---
    // Thrust acts in forward direction
    final forwardDir = orientation.rotate(Vector3(0, 0, -1));
    addForce(forwardDir * (throttle * maxThrust));

    // Gravity is handled by PhysicsWorld
    super.update(dt);
  }
}
