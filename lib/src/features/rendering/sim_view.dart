import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vector_math/vector_math_64.dart' as v64;
import '../aircraft/aircraft_controller.dart';
import '../aircraft/aircraft.dart';
import '../world/terrain.dart';
import '../audio/audio_controller.dart';
import 'pause_menu.dart';

class SimView extends ConsumerStatefulWidget {
  const SimView({super.key});

  @override
  ConsumerState<SimView> createState() => _SimViewState();
}

class _SimViewState extends ConsumerState<SimView>
    with SingleTickerProviderStateMixin {
  late AnimationController _repaintController;
  bool _isPaused = false;

  @override
  void initState() {
    super.initState();
    _repaintController = AnimationController(
      vsync: this,
      duration: const Duration(days: 1),
    )..repeat();

    // Initialize and start audio after first frame
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        final audio = ref.read(audioControllerProvider);
        await audio.startAudio();
      } catch (e) {
        print('Audio initialization warning: $e');
      }
    });
  }

  @override
  void dispose() {
    _repaintController.dispose();
    super.dispose();
  }

  void _togglePause() {
    setState(() {
      _isPaused = !_isPaused;
      if (_isPaused) {
        _repaintController.stop();
      } else {
        _repaintController.repeat();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = ref.watch(aircraftControllerProvider);
    final audio = ref.watch(audioControllerProvider);

    // Update audio in sync with aircraft state (only when not paused)
    if (!_isPaused) {
      final aircraft = controller.aircraft;
      audio.updateEngineSound(
        aircraft.throttle,
        aircraft.airspeed * 100, // Convert to more reasonable scale
        altitude: aircraft.altitude,
      );
      audio.updateWindSound(aircraft.airspeed * 50);
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          AnimatedBuilder(
            animation: _repaintController,
            builder: (context, child) {
              return CustomPaint(
                painter: WorldPainter(
                  controller.aircraft,
                  controller.cameraSystem.getViewMatrix(),
                ),
                size: Size.infinite,
              );
            },
          ),

          if (!_isPaused) ...[
            Positioned(top: 40, left: 20, child: _buildTelemetry(controller)),
            Positioned(
              bottom: 20,
              left: 20,
              right: 20,
              child: _buildControls(controller),
            ),
            Positioned(
              top: 40,
              right: 20,
              child: IconButton(
                icon: const Icon(Icons.pause, color: Colors.white),
                onPressed: _togglePause,
              ),
            ),
          ],

          if (_isPaused) PauseMenu(onResume: _togglePause),
        ],
      ),
    );
  }

  Widget _buildTelemetry(AircraftController controller) {
    final a = controller.aircraft;
    final speedKts = (a.airspeed * 1.94384).toStringAsFixed(1);
    final altFt = (a.altitude * 3.28084).toStringAsFixed(0);
    final climb = (a.velocity.y * 60 * 3.28084).toStringAsFixed(0);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.7),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.greenAccent.withOpacity(0.3)),
      ),
      child: DefaultTextStyle(
        style: const TextStyle(
          color: Colors.greenAccent,
          fontFamily: 'monospace',
          fontSize: 14,
          fontWeight: FontWeight.bold,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("ALT: $altFt ft"),
            Text("SPD: $speedKts kts"),
            Text("V/S: $climb ft/min"),
            Text("THR: ${(a.throttle * 100).toStringAsFixed(0)}%"),
            if (a.gear > 0.5)
              const Text("GEAR: DOWN", style: TextStyle(color: Colors.green)),
            if (a.flaps > 0) Text("FLAPS: ${(a.flaps * 30).toInt()}°"),
          ],
        ),
      ),
    );
  }

  Widget _buildControls(AircraftController controller) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("Throttle", style: TextStyle(color: Colors.white)),
            SizedBox(
              height: 150,
              child: RotatedBox(
                quarterTurns: -1,
                child: Slider(
                  value: controller.aircraft.throttle,
                  onChanged: (v) => controller.setThrottle(v),
                ),
              ),
            ),
          ],
        ),

        FloatingActionButton(
          heroTag: "cam",
          mini: true,
          onPressed: controller.toggleCamera,
          backgroundColor: Colors.blue.withOpacity(0.7),
          child: const Icon(Icons.videocam),
        ),

        FloatingActionButton(
          heroTag: "gear",
          mini: true,
          onPressed: controller.toggleGear,
          backgroundColor: controller.aircraft.gear > 0.5
              ? Colors.green.withOpacity(0.7)
              : Colors.grey.withOpacity(0.7),
          child: const Icon(Icons.flight_land),
        ),

        FloatingActionButton(
          heroTag: "flaps",
          mini: true,
          onPressed: controller.cycleFlaps,
          backgroundColor: Colors.orange.withOpacity(0.7),
          child: Text(
            "F${(controller.aircraft.flaps * 30).toInt()}",
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),

        Container(
          width: 150,
          height: 150,
          decoration: BoxDecoration(
            color: Colors.white10,
            border: Border.all(color: Colors.white30),
            borderRadius: BorderRadius.circular(75),
          ),
          child: GestureDetector(
            onPanUpdate: (details) {
              final dx = details.delta.dx / 50.0;
              final dy = details.delta.dy / 50.0;
              controller.setControlStick(
                controller.aircraft.aileronInput + dx,
                controller.aircraft.elevatorInput + dy,
              );
            },
            onPanEnd: (_) => controller.setControlStick(0, 0),
            child: const Center(
              child: Icon(Icons.gamepad, color: Colors.white, size: 48),
            ),
          ),
        ),
      ],
    );
  }
}

class WorldPainter extends CustomPainter {
  WorldPainter(this.aircraft, this.viewMatrix);
  final Aircraft aircraft;
  final v64.Matrix4 viewMatrix;

  @override
  void paint(Canvas canvas, Size size) {
    final aspectRatio = size.width / size.height;
    final projMatrix = v64.makePerspectiveMatrix(
      v64.radians(60),
      aspectRatio,
      1.0,
      10000.0,
    );
    final viewProj = projMatrix * viewMatrix;

    Offset? project(v64.Vector3 v) {
      final v4 = v64.Vector4(v.x, v.y, v.z, 1.0);
      final clipped = viewProj * v4;
      if (clipped.w <= 0) return null;
      final ndc = v64.Vector3(clipped.x / clipped.w, clipped.y / clipped.w, 0);
      return Offset(
        (ndc.x + 1) * 0.5 * size.width,
        (1 - ndc.y) * 0.5 * size.height,
      );
    }

    // Sky gradient
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height * 0.6),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF0B1929), Color(0xFF1E3A5C), Color(0xFF4A90E2)],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height * 0.6)),
    );

    // Ground gradient
    canvas.drawRect(
      Rect.fromLTWH(0, size.height * 0.6, size.width, size.height * 0.4),
      Paint()
        ..shader =
            const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF8B7355), Color(0xFF3A5A40), Color(0xFF2D4936)],
            ).createShader(
              Rect.fromLTWH(
                0,
                size.height * 0.6,
                size.width,
                size.height * 0.4,
              ),
            ),
    );

    // Terrain grid
    final terrainPaint = Paint()
      ..color = Colors.green.withOpacity(0.4)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;
    const gridSize = 200.0;
    const gridRadius = 15;
    final startX =
        (aircraft.position.x / gridSize).floor() * gridSize -
        (gridRadius * gridSize);
    final startZ =
        (aircraft.position.z / gridSize).floor() * gridSize -
        (gridRadius * gridSize);

    for (var i = 0; i <= gridRadius * 2; i++) {
      for (var j = 0; j <= gridRadius * 2; j++) {
        final x = startX + i * gridSize;
        final z = startZ + j * gridSize;
        final p1 = project(v64.Vector3(x, Terrain.getHeight(x, z), z));
        if (p1 == null) continue;

        if (i < gridRadius * 2) {
          final x2 = startX + (i + 1) * gridSize;
          final p2 = project(v64.Vector3(x2, Terrain.getHeight(x2, z), z));
          if (p2 != null) canvas.drawLine(p1, p2, terrainPaint);
        }

        if (j < gridRadius * 2) {
          final z3 = startZ + (j + 1) * gridSize;
          final p3 = project(v64.Vector3(x, Terrain.getHeight(x, z3), z3));
          if (p3 != null) canvas.drawLine(p1, p3, terrainPaint);
        }
      }
    }

    // Aircraft
    v64.Vector3 t(v64.Vector3 local) =>
        aircraft.position + aircraft.orientation.rotate(local);
    final pNose = project(t(v64.Vector3(0, 0, -4)));
    final pTail = project(t(v64.Vector3(0, 0, 4)));
    final pRW = project(t(v64.Vector3(5, 0, 0)));
    final pLW = project(t(v64.Vector3(-5, 0, 0)));
    final pTop = project(t(v64.Vector3(0, 2, 0)));

    if (pNose != null &&
        pTail != null &&
        pRW != null &&
        pLW != null &&
        pTop != null) {
      final planePaint = Paint()
        ..color = Colors.amber
        ..strokeWidth = 3
        ..style = PaintingStyle.stroke;
      final path = Path()
        ..moveTo(pNose.dx, pNose.dy)
        ..lineTo(pTop.dx, pTop.dy)
        ..lineTo(pTail.dx, pTail.dy)
        ..lineTo(pNose.dx, pNose.dy)
        ..moveTo(pRW.dx, pRW.dy)
        ..lineTo(pTop.dx, pTop.dy)
        ..lineTo(pLW.dx, pLW.dy)
        ..lineTo(pRW.dx, pRW.dy);

      final hStabL = project(t(v64.Vector3(-2, 0, 3.5)));
      final hStabR = project(t(v64.Vector3(2, 0, 3.5)));
      if (hStabL != null && hStabR != null) {
        path.moveTo(hStabL.dx, hStabL.dy);
        path.lineTo(pTail.dx, pTail.dy);
        path.lineTo(hStabR.dx, hStabR.dy);
      }

      canvas.drawPath(path, planePaint);
    }
  }

  @override
  bool shouldRepaint(covariant WorldPainter oldDelegate) => true;
}
