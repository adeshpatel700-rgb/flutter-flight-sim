class AircraftConfig {
  const AircraftConfig({
    required this.mass,
    required this.wingArea,
    required this.wingspan,
    required this.length,
    required this.height,
    required this.maxThrust,
  });

  final double mass; // kg
  final double wingArea; // m^2
  final double wingspan; // m
  final double length; // m
  final double height; // m
  final double maxThrust; // N
}

const cessna172Properties = AircraftConfig(
  mass: 1111.0, // Max takeoff weight approx
  wingArea: 16.2,
  wingspan: 11.0,
  length: 8.28,
  height: 2.72,
  maxThrust: 2000.0, // Approx 160hp -> ~2000N thrust at best? Actually static thrust is higher, roughly 3000N?
  // Let's settle for 3000N for responsiveness
);
