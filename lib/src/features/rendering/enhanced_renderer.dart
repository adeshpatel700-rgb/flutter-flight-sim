import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'package:vector_math/vector_math_64.dart' as v64;
import '../aircraft/aircraft.dart';
import '../world/terrain.dart';
import 'camera_system.dart';

/// Enhanced 3D renderer with shaded polygons, skybox, and improved visuals
class EnhancedAircraftPainter extends CustomPainter {
  EnhancedAircraftPainter(this.aircraft, this.terrain, this.cameraSystem);

  final Aircraft aircraft;
  final Terrain terrain;
  final CameraSystem cameraSystem;

  // Sun direction for lighting
  final v64.Vector3 _sunDirection = v64.Vector3(0.3, -0.8, 0.5).normalized();

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    // Draw sky gradient
    _drawSky(canvas, size);

    // Draw terrain with shading
    _drawTerrain(canvas, size, center);

    // Draw aircraft with shading
    _drawAircraft(canvas, size, center);

    // Draw horizon line for reference
    _drawHorizonLine(canvas, size, center);
  }

  void _drawSky(Canvas canvas, Size size) {
    // Get camera roll for rotating sky
    final roll = _extractRoll(aircraft.orientation);

    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.rotate(roll);
    canvas.translate(-size.width / 2, -size.height / 2);

    // Sky gradient (top to horizon)
    final skyRect = Rect.fromLTWH(0, 0, size.width, size.height * 0.6);
    final skyGradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        const Color(0xFF0B1929), // Deep blue at zenith
        const Color(0xFF1E3A5C), // Medium blue
        const Color(0xFF4A90E2), // Light blue at horizon
      ],
    );
    canvas.drawRect(
      skyRect,
      Paint()..shader = skyGradient.createShader(skyRect),
    );

    // Ground gradient (horizon to bottom)
    final groundRect = Rect.fromLTWH(
      0,
      size.height * 0.6,
      size.width,
      size.height * 0.4,
    );
    final groundGradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        const Color(0xFF8B7355), // Horizon brown
        const Color(0xFF3A5A40), // Dark green
        const Color(0xFF2D4936), // Darker green at bottom
      ],
    );
    canvas.drawRect(
      groundRect,
      Paint()..shader = groundGradient.createShader(groundRect),
    );

    canvas.restore();

    // Draw simple clouds
    _drawClouds(canvas, size);
  }

  void _drawClouds(Canvas canvas, Size size) {
    final cloudPaint = Paint()
      ..color = Colors.white.withOpacity(0.6)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 15);

    // Generate some clouds based on aircraft position (pseudo-random but stable)
    final seed =
        (aircraft.position.x / 500).floor() +
        (aircraft.position.z / 500).floor();
    final random = math.Random(seed);

    for (int i = 0; i < 8; i++) {
      final x = ((seed * 123 + i * 456) % 1000) / 1000.0 * size.width;
      final y = ((seed * 789 + i * 234) % 400) / 1000.0 * size.height * 0.4;
      final radius = 40.0 + ((seed * 345 + i * 678) % 30);

      canvas.drawCircle(Offset(x, y), radius, cloudPaint);
      canvas.drawCircle(
        Offset(x + radius * 0.7, y + radius * 0.3),
        radius * 0.8,
        cloudPaint,
      );
      canvas.drawCircle(
        Offset(x - radius * 0.5, y + radius * 0.2),
        radius * 0.7,
        cloudPaint,
      );
    }
  }

  void _drawHorizonLine(Canvas canvas, Size size, Offset center) {
    final pitch = _extractPitch(aircraft.orientation);
    final roll = _extractRoll(aircraft.orientation);

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(roll);

    // Horizon line
    final horizonY = pitch * size.height * 0.8;
    final horizonPaint = Paint()
      ..color = Colors.white.withOpacity(0.4)
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    canvas.drawLine(
      Offset(-size.width, horizonY),
      Offset(size.width, horizonY),
      horizonPaint,
    );

    canvas.restore();
  }

  void _drawTerrain(Canvas canvas, Size size, Offset center) {
    final cameraPos = cameraSystem.position;
    final targetDir = (cameraSystem.target - cameraPos).normalized();
    final cameraRot = _directionToQuaternion(targetDir, cameraSystem.up);

    // Draw terrain grid with shading
    final gridSize = 50.0;
    final gridRange = 10;
    final int centerX = (cameraPos.x / gridSize).floor();
    final int centerZ = (cameraPos.z / gridSize).floor();

    final paintCache = <String, Paint>{};

    for (int ix = centerX - gridRange; ix < centerX + gridRange; ix++) {
      for (int iz = centerZ - gridRange; iz < centerZ + gridRange; iz++) {
        // Quad vertices
        final v1 = v64.Vector3(ix * gridSize, 0, iz * gridSize);
        final v2 = v64.Vector3((ix + 1) * gridSize, 0, iz * gridSize);
        final v3 = v64.Vector3((ix + 1) * gridSize, 0, (iz + 1) * gridSize);
        final v4 = v64.Vector3(ix * gridSize, 0, (iz + 1) * gridSize);

        // Sample terrain height
        v1.y = Terrain.getHeight(v1.x, v1.z);
        v2.y = Terrain.getHeight(v2.x, v2.z);
        v3.y = Terrain.getHeight(v3.x, v3.z);
        v4.y = Terrain.getHeight(v4.x, v4.z);

        // Project to screen
        final p1 = _projectPoint(v1, cameraPos, cameraRot, center, size);
        final p2 = _projectPoint(v2, cameraPos, cameraRot, center, size);
        final p3 = _projectPoint(v3, cameraPos, cameraRot, center, size);
        final p4 = _projectPoint(v4, cameraPos, cameraRot, center, size);

        if (p1 == null || p2 == null || p3 == null || p4 == null) continue;

        // Calculate quad normal for lighting
        final edge1 = v2 - v1;
        final edge2 = v4 - v1;
        final normal = edge1.cross(edge2).normalized();

        // Lighting calculation
        final lightDot = math.max(0.0, -normal.dot(_sunDirection));
        final ambient = 0.4;
        final brightness = ambient + (1.0 - ambient) * lightDot;

        // Base color varies by position (grass with some variation)
        final noiseColor = ((ix * 127 + iz * 251) % 100) / 100.0;
        final baseColor = Color.lerp(
          const Color(0xFF4A7C59),
          const Color(0xFF5A9267),
          noiseColor,
        )!;

        final shadedColor = Color.fromRGBO(
          (baseColor.red * brightness).clamp(0, 255).toInt(),
          (baseColor.green * brightness).clamp(0, 255).toInt(),
          (baseColor.blue * brightness).clamp(0, 255).toInt(),
          1.0,
        );

        final key = '${shadedColor.value}';
        final paint = paintCache.putIfAbsent(
          key,
          () => Paint()
            ..color = shadedColor
            ..style = PaintingStyle.fill,
        );

        // Draw filled quad
        final path = Path()
          ..moveTo(p1.dx, p1.dy)
          ..lineTo(p2.dx, p2.dy)
          ..lineTo(p3.dx, p3.dy)
          ..lineTo(p4.dx, p4.dy)
          ..close();

        canvas.drawPath(path, paint);

        // Draw grid lines for definition
        final gridPaint = Paint()
          ..color = Colors.black.withOpacity(0.15)
          ..strokeWidth = 0.5
          ..style = PaintingStyle.stroke;

        canvas.drawPath(path, gridPaint);
      }
    }
  }

  void _drawAircraft(Canvas canvas, Size size, Offset center) {
    final cameraPos = cameraSystem.position;
    final targetDir = (cameraSystem.target - cameraPos).normalized();
    final cameraRot = _directionToQuaternion(targetDir, cameraSystem.up);

    // Enhanced aircraft geometry
    final vertices = _createAircraftGeometry();
    final faces = _createAircraftFaces();

    // Transform vertices to world space
    final worldVertices = <v64.Vector3>[];
    final aircraftTransform = _createModelMatrix(
      aircraft.position,
      aircraft.orientation,
    );

    for (final vertex in vertices) {
      worldVertices.add(aircraftTransform.transform3(vertex));
    }

    // Draw faces with backface culling and shading
    for (final face in faces) {
      final v1 = worldVertices[face.v1];
      final v2 = worldVertices[face.v2];
      final v3 = worldVertices[face.v3];

      // Calculate face normal
      final edge1 = v2 - v1;
      final edge2 = v3 - v1;
      final normal = edge1.cross(edge2).normalized();

      // View direction for backface culling
      final viewDir = (v1 - cameraPos).normalized();
      if (normal.dot(viewDir) > 0) continue; // Back face

      // Project to screen
      final p1 = _projectPoint(v1, cameraPos, cameraRot, center, size);
      final p2 = _projectPoint(v2, cameraPos, cameraRot, center, size);
      final p3 = _projectPoint(v3, cameraPos, cameraRot, center, size);

      if (p1 == null || p2 == null || p3 == null) continue;

      // Lighting
      final lightDot = math.max(0.0, -normal.dot(_sunDirection));
      final ambient = 0.3;
      final brightness = ambient + (1.0 - ambient) * lightDot;

      final shadedColor = Color.fromRGBO(
        (face.color.red * brightness).clamp(0, 255).toInt(),
        (face.color.green * brightness).clamp(0, 255).toInt(),
        (face.color.blue * brightness).clamp(0, 255).toInt(),
        1.0,
      );

      // Draw face
      final path = Path()
        ..moveTo(p1.dx, p1.dy)
        ..lineTo(p2.dx, p2.dy)
        ..lineTo(p3.dx, p3.dy)
        ..close();

      canvas.drawPath(path, Paint()..color = shadedColor);

      // Draw edges
      canvas.drawPath(
        path,
        Paint()
          ..color = Colors.black.withOpacity(0.3)
          ..strokeWidth = 1.0
          ..style = PaintingStyle.stroke,
      );
    }
  }

  List<v64.Vector3> _createAircraftGeometry() {
    // Enhanced Cessna 172-like geometry
    return [
      // Fuselage
      v64.Vector3(0, 0, -3), // 0: Nose
      v64.Vector3(-0.5, -0.3, -2.5), // 1: Nose bottom left
      v64.Vector3(0.5, -0.3, -2.5), // 2: Nose bottom right
      v64.Vector3(-0.6, 0.2, -2), // 3: Cockpit left
      v64.Vector3(0.6, 0.2, -2), // 4: Cockpit right
      v64.Vector3(-0.6, -0.3, 0), // 5: Mid left
      v64.Vector3(0.6, -0.3, 0), // 6: Mid right
      v64.Vector3(-0.4, 0, 2), // 7: Tail left
      v64.Vector3(0.4, 0, 2), // 8: Tail right
      v64.Vector3(0, 0.2, 2.5), // 9: Tail top
      // Wings
      v64.Vector3(-5, 0, -0.5), // 10: Left wing tip
      v64.Vector3(-0.8, 0, -1), // 11: Left wing root front
      v64.Vector3(-0.8, 0, 0.5), // 12: Left wing root back
      v64.Vector3(5, 0, -0.5), // 13: Right wing tip
      v64.Vector3(0.8, 0, -1), // 14: Right wing root front
      v64.Vector3(0.8, 0, 0.5), // 15: Right wing root back
      // Horizontal stabilizer
      v64.Vector3(-1.5, 0.2, 2.2), // 16: Left stabilizer
      v64.Vector3(1.5, 0.2, 2.2), // 17: Right stabilizer
      v64.Vector3(0, 0.2, 2.8), // 18: Stabilizer back
      // Vertical stabilizer
      v64.Vector3(0, 1.2, 2.2), // 19: Vertical stabilizer top
      // Propeller
      v64.Vector3(0, 1, -3.2), // 20: Prop blade 1 top
      v64.Vector3(0, -1, -3.2), // 21: Prop blade 1 bottom
      v64.Vector3(1, 0, -3.2), // 22: Prop blade 2 right
      v64.Vector3(-1, 0, -3.2), // 23: Prop blade 2 left
    ];
  }

  List<_Face> _createAircraftFaces() {
    const fuselageColor = Color(0xFFE0E0E0); // Light gray
    const wingColor = Color(0xFFC0C0C0); // Gray
    const propColor = Color(0xFF404040); // Dark gray

    return [
      // Fuselage
      _Face(0, 1, 3, fuselageColor),
      _Face(0, 3, 4, fuselageColor),
      _Face(0, 4, 2, fuselageColor),
      _Face(1, 2, 6, fuselageColor),
      _Face(1, 6, 5, fuselageColor),
      _Face(3, 5, 7, fuselageColor),
      _Face(4, 6, 8, fuselageColor),
      _Face(7, 8, 9, fuselageColor),
      _Face(3, 7, 9, fuselageColor),
      _Face(4, 8, 9, fuselageColor),

      // Left wing
      _Face(10, 11, 12, wingColor),
      _Face(11, 3, 5, wingColor),
      _Face(11, 5, 12, wingColor),

      // Right wing
      _Face(13, 15, 14, wingColor),
      _Face(14, 6, 4, wingColor),
      _Face(14, 15, 6, wingColor),

      // Horizontal stabilizer
      _Face(16, 18, 17, wingColor),
      _Face(16, 9, 18, wingColor),
      _Face(17, 18, 9, wingColor),

      // Vertical stabilizer
      _Face(9, 19, 7, wingColor),
      _Face(9, 8, 19, wingColor),

      // Propeller (rotates in real game)
      _Face(0, 20, 21, propColor),
      _Face(0, 22, 23, propColor),
    ];
  }

  v64.Matrix4 _createModelMatrix(
    v64.Vector3 position,
    v64.Quaternion orientation,
  ) {
    final rotMatrix = v64.Matrix4.identity();
    rotMatrix.setFromTranslationRotation(position, orientation);
    return rotMatrix;
  }

  Offset? _projectPoint(
    v64.Vector3 worldPos,
    v64.Vector3 cameraPos,
    v64.Quaternion cameraRot,
    Offset center,
    Size size,
  ) {
    // Transform to camera space
    var relative = worldPos - cameraPos;

    // Simple camera-relative positioning (close enough for rendering)
    // For perfect rotation, would need proper matrix transformation
    final distance = relative.length;

    // Perspective projection
    if (relative.z >= 0) return null; // Behind camera (simplified check)

    final fov = 60.0 * math.pi / 180.0;
    final scale = size.height / (2 * math.tan(fov / 2));

    final x = center.dx - (relative.x * scale / relative.z.abs());
    final y = center.dy - (relative.y * scale / relative.z.abs());

    // Check if on screen
    if (x < -size.width || x > size.width * 2) return null;
    if (y < -size.height || y > size.height * 2) return null;

    return Offset(x, y);
  }

  v64.Quaternion _directionToQuaternion(v64.Vector3 forward, v64.Vector3 up) {
    // Simple approximation: create quaternion from look direction
    // For better results, use a proper look-at matrix conversion
    final yaw = math.atan2(forward.x, -forward.z);
    final pitch = math.asin(forward.y);

    // Create quaternion from Euler angles (yaw, pitch, 0 roll)
    final qYaw = v64.Quaternion.axisAngle(v64.Vector3(0, 1, 0), yaw);
    final qPitch = v64.Quaternion.axisAngle(v64.Vector3(1, 0, 0), pitch);
    return qYaw * qPitch;
  }

  double _extractPitch(v64.Quaternion quat) {
    final sinPitch = 2.0 * (quat.w * quat.y - quat.z * quat.x);
    if (sinPitch.abs() >= 1) {
      return math.pi / 2 * sinPitch.sign;
    }
    return math.asin(sinPitch);
  }

  double _extractRoll(v64.Quaternion quat) {
    final sinRoll = 2.0 * (quat.w * quat.x + quat.y * quat.z);
    final cosRoll = 1.0 - 2.0 * (quat.x * quat.x + quat.y * quat.y);
    return math.atan2(sinRoll, cosRoll);
  }

  @override
  bool shouldRepaint(covariant EnhancedAircraftPainter oldDelegate) {
    return true; // Always repaint for animation
  }
}

class _Face {
  const _Face(this.v1, this.v2, this.v3, this.color);

  final int v1, v2, v3;
  final Color color;
}
