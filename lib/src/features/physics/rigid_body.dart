import 'package:vector_math/vector_math_64.dart';

/// Represents a physical object with mass, position, and velocity.
class RigidBody {
  RigidBody({
    required this.mass,
    required Matrix3 inertiaTensor,
    Vector3? position,
    Vector3? velocity,
    Quaternion? orientation,
    Vector3? angularVelocity,
  }) : position = position ?? Vector3.zero(),
       velocity = velocity ?? Vector3.zero(),
       orientation = orientation ?? Quaternion.identity(),
       angularVelocity = angularVelocity ?? Vector3.zero(),
       _inverseInertiaTensor = Matrix3.copy(inertiaTensor)..invert();

  double mass;
  Vector3 position;
  Vector3 velocity;
  Quaternion orientation;
  Vector3 angularVelocity;

  /// Inverse Inertia Tensor (Body Space) - precomputed for efficiency
  final Matrix3 _inverseInertiaTensor;

  Vector3 acceleration = Vector3.zero();
  Vector3 accumulatedForce = Vector3.zero();
  Vector3 accumulatedTorque = Vector3.zero();

  void addForce(Vector3 force) {
    accumulatedForce.add(force);
  }

  void addTorque(Vector3 torque) {
    accumulatedTorque.add(torque);
  }

  /// Adds a force at a specific point in world coordinates.
  /// Results in both linear force and torque.
  void addForceAtPoint(Vector3 force, Vector3 point) {
    addForce(force);

    // Torque = r x F
    final r = point - position;
    final torque = r.cross(force);
    addTorque(torque);
  }

  void update(double dt) {
    if (mass <= 0) return;

    // Linear Motion
    acceleration = accumulatedForce / mass;
    velocity.add(acceleration * dt);
    position.add(velocity * dt);

    // Angular Motion
    // Angular Acceleration = I^-1 * (Torque - w x (I * w)) -> Euler's equation for rigid body dynamics
    // Simplified: alpha = I^-1 * Torque (ignoring gyroscopic term for now for stability/simplicity first)

    // Transform Torque to local space? Inertia tensor is usually body space.
    // However, typical simple physics engines often use World Space Inertia Tensor: I_world = R * I_body * R^T
    // Let's stick to world space calculation for clarity.

    final rotationMatrix = orientation.asRotationMatrix();
    final worldInverseInertia =
        rotationMatrix * _inverseInertiaTensor * rotationMatrix.transposed();

    final angularAcceleration = worldInverseInertia.transformed(
      accumulatedTorque,
    );

    angularVelocity.add(angularAcceleration * dt);

    // Update Orientation: q_new = q + 0.5 * w * q * dt
    final wQuat = Quaternion(
      angularVelocity.x,
      angularVelocity.y,
      angularVelocity.z,
      0,
    );
    final qDot = (wQuat * orientation).scaled(0.5);

    orientation = Quaternion(
      orientation.x + qDot.x * dt,
      orientation.y + qDot.y * dt,
      orientation.z + qDot.z * dt,
      orientation.w + qDot.w * dt,
    )..normalize();

    // Reset accumulators
    accumulatedForce.setZero();
    accumulatedTorque.setZero();
  }
}
