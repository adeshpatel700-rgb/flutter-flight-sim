import 'package:vector_math/vector_math_64.dart';
import '../world/terrain.dart';
import 'rigid_body.dart';

class PhysicsWorld {
  // Global constants
  static final Vector3 gravity = Vector3(0, -9.81, 0);
  static const double airDensitySeaLevel = 1.225; // kg/m^3

  final List<RigidBody> _bodies = [];

  void addBody(RigidBody body) {
    _bodies.add(body);
  }

  void removeBody(RigidBody body) {
    _bodies.remove(body);
  }

  void update(double dt) {
    for (final body in _bodies) {
      // Apply gravity
      // F_gravity = m * g
      if (body.mass > 0) {
        body.addForce(PhysicsWorld.gravity * body.mass);
      }

      body.update(dt);
      
      // Ground Collision
      final groundHeight = Terrain.getHeight(body.position.x, body.position.z);
      if (body.position.y < groundHeight) {
        // Simple ground response
        body.position.y = groundHeight;
        
        // Kill vertical velocity if falling
        if (body.velocity.y < 0) {
           body.velocity.y = 0;
           // Apply friction?
        }
      }
    }
  }
}
