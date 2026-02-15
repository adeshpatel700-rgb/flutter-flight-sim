import 'dart:math' as math;

class Terrain {
  // Simple Procedural Terrain using Sine waves for now
  // In production, use Perlin/Simplex noise
  
  static double getHeight(double x, double z) {
    // Base rolling hills
    double h = 0;
    
    // Low frequency
    h += math.sin(x * 0.001) * math.cos(z * 0.001) * 50.0;
    
    // Medium frequency
    h += math.sin(x * 0.005 + 100) * math.cos(z * 0.005 + 50) * 20.0;
    
    // High frequency detail
    h += math.sin(x * 0.02) * math.cos(z * 0.02) * 2.0;
    
    // Flatten at 0 for "sea level" or runway area?
    // Let's make a flat area at 0,0 for runway
    final dist = math.sqrt(x*x + z*z);
    if (dist < 2000) {
      // Smooth blend to 0
      final blend = (dist / 2000.0).clamp(0.0, 1.0);
      blend * blend * (3 - 2 * blend); // smoothstep
      h *= blend;
    }
    
    return h;
  }
}
