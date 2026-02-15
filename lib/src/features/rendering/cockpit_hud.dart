import 'package:flutter/material.dart';
import 'package:vector_math/vector_math_64.dart' as v64;
import '../aircraft/aircraft.dart';
import 'instruments/attitude_indicator.dart';
import 'instruments/airspeed_indicator.dart';
import 'instruments/altimeter.dart';
import 'instruments/heading_vsi.dart';
import 'dart:math' as math;

/// Cockpit HUD displaying instrument panel for cockpit view
class CockpitHUD extends StatelessWidget {
  const CockpitHUD({super.key, required this.aircraft});

  final Aircraft aircraft;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.transparent, Colors.black.withOpacity(0.7)],
          stops: const [0.0, 0.3],
        ),
      ),
      child: Column(
        children: [
          const Spacer(),
          // Instrument panel (six-pack layout)
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: _buildInstrumentPanel(),
          ),
          // Engine instruments and controls
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 8.0,
            ),
            child: _buildEnginePanel(),
          ),
        ],
      ),
    );
  }

  Widget _buildInstrumentPanel() {
    // Classic "six-pack" arrangement:
    // Row 1: Airspeed | Attitude | Altimeter
    // Row 2: Turn Coordinator | Heading | VSI

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[900]!.withOpacity(0.85),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[700]!, width: 2),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Top row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              AirspeedIndicator(
                airspeed: aircraft.airspeed * 1.94384, // m/s to knots
                size: 150,
              ),
              AttitudeIndicator(
                pitch: aircraft
                    .alpha, // Using angle of attack as pitch approximation
                roll: _extractRoll(aircraft.orientation),
                size: 150,
              ),
              Altimeter(
                altitude: aircraft.altitude * 3.28084, // meters to feet
                size: 150,
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Bottom row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildTurnCoordinator(),
              HeadingIndicator(
                heading: _extractHeading(aircraft.orientation),
                size: 150,
              ),
              VerticalSpeedIndicator(
                verticalSpeed: aircraft.velocity.y * 196.85, // m/s to fpm
                size: 150,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTurnCoordinator() {
    // Simple turn coordinator placeholder
    return Container(
      width: 150,
      height: 150,
      decoration: BoxDecoration(
        color: Colors.grey[850],
        shape: BoxShape.circle,
        border: Border.all(color: Colors.grey[700]!, width: 4),
      ),
      child: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.commit, color: Colors.white, size: 40),
            SizedBox(height: 8),
            Text(
              'TURN\nCOORD',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white70, fontSize: 10),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEnginePanel() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.7),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildGauge('RPM', _calculateRPM(), '2700', Colors.green),
          _buildGauge('FUEL', 75, '100', Colors.blue),
          _buildGauge('OIL T', 180, '240', Colors.amber),
          _buildGauge('OIL P', 65, '100', Colors.green),
          _buildIndicators(),
        ],
      ),
    );
  }

  Widget _buildGauge(String label, double value, String max, Color color) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 10),
        ),
        const SizedBox(height: 4),
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: Colors.grey[900],
            shape: BoxShape.circle,
            border: Border.all(color: color, width: 2),
          ),
          child: Center(
            child: Text(
              value.toInt().toString(),
              style: TextStyle(
                color: color,
                fontSize: 18,
                fontWeight: FontWeight.bold,
                fontFamily: 'monospace',
              ),
            ),
          ),
        ),
        Text(max, style: const TextStyle(color: Colors.white38, fontSize: 8)),
      ],
    );
  }

  Widget _buildIndicators() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildLightIndicator('L', aircraft.gear > 0.5, Colors.green),
        const SizedBox(height: 4),
        _buildLightIndicator('N', aircraft.gear > 0.5, Colors.green),
        const SizedBox(height: 4),
        _buildLightIndicator('R', aircraft.gear > 0.5, Colors.green),
        const SizedBox(height: 8),
        Text(
          'FLAPS ${(aircraft.flaps * 40).toInt()}°',
          style: const TextStyle(
            color: Colors.cyan,
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildLightIndicator(String label, bool on, Color color) {
    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        color: on ? color : Colors.grey[800],
        shape: BoxShape.circle,
        boxShadow: on
            ? [BoxShadow(color: color, blurRadius: 8, spreadRadius: 2)]
            : null,
      ),
      child: Center(
        child: Text(
          label,
          style: TextStyle(
            color: on ? Colors.black : Colors.white30,
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  double _calculateRPM() {
    // Simplified RPM calculation: throttle + propeller load
    final baseRPM = 800.0; // Idle RPM
    final maxRPM = 2700.0; // Max RPM
    final rpmRange = maxRPM - baseRPM;

    // RPM decreases with higher airspeed (propeller load)
    final loadFactor = 1.0 - (aircraft.airspeed / 150.0).clamp(0.0, 0.3);

    return baseRPM + (aircraft.throttle * rpmRange * loadFactor);
  }

  double _extractRoll(v64.Quaternion quat) {
    // Extract roll from quaternion
    final sinRoll = 2.0 * (quat.w * quat.x + quat.y * quat.z);
    final cosRoll = 1.0 - 2.0 * (quat.x * quat.x + quat.y * quat.y);
    return math.atan2(sinRoll, cosRoll);
  }

  double _extractHeading(v64.Quaternion quat) {
    // Extract yaw (heading) from quaternion
    final sinYaw = 2.0 * (quat.w * quat.z + quat.x * quat.y);
    final cosYaw = 1.0 - 2.0 * (quat.y * quat.y + quat.z * quat.z);
    return math.atan2(sinYaw, cosYaw);
  }
}
