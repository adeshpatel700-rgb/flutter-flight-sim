import 'package:vector_math/vector_math_64.dart';
import 'dart:math' as math;

class Aerodynamics {
  // Constants for standard atmosphere
  static const double seaLevelPressure = 101325.0; // Pa
  static const double seaLevelTemperature = 288.15; // K
  static const double gasConstant = 287.05; // J/(kg·K)
  static const double temperatureLapseRate = -0.0065; // K/m

  /// Calculates air density at a given altitude (International Standard Atmosphere).
  static double calculateAirDensity(double altitude) {
    if (altitude > 11000) {
      // Stratosphere model needed for >11km, but clamping for simplicity
      return 0.364; 
    }
    
    final temperature = seaLevelTemperature + (temperatureLapseRate * altitude);
    final pressure = seaLevelPressure * math.pow(1 + (temperatureLapseRate * altitude) / seaLevelTemperature, 5.2561);
    
    return pressure / (gasConstant * temperature);
  }

  /// Calculates Lift Coefficient (CL) based on Angle of Attack (alpha) in radians.
  /// Includes a simplified stall model.
  static double calculateLiftCoefficient(double alphaRadians, {double flapAngle = 0}) {
    // Basic linear lift curve: CL = 2 * pi * alpha
    // Flaps increase CL_max and shift the curve
    
    double cl = 2 * math.pi * (alphaRadians + flapAngle * 0.5);
    
    // Stall handling
    // Stall angle approx 15 degrees (0.26 rad)
    const stallAngle = 0.26;
    const stallDropOff = 0.4; // How much lift remains after deep stall

    if (alphaRadians.abs() > stallAngle) {
       // Simple post-stall model: Lift drops significantly
       final sign = alphaRadians.sign;
       final excessShadow = alphaRadians.abs() - stallAngle;
       // Smooth cliff drop
       final factor = math.exp(-excessShadow * 2); 
       cl = sign * (2 * math.pi * stallAngle) * factor + (sign * stallDropOff * excessShadow);
    }
    
    return cl;
  }

  /// Calculates Drag Coefficient (CD).
  static double calculateDragCoefficient(double alphaRadians, {double flapAngle = 0, double gearFactor = 0}) {
    // CD = CD0 + k * CL^2 (Induced Drag)
    const cd0 = 0.025; // Parasitic drag base
    const k = 0.045; // Induced drag factor
    
    // Flaps and gear add parasitic drag
    final flapDrag = 0.05 * flapAngle;
    final gearDrag = 0.02 * gearFactor; // 0 to 1
    
    // Using simple alpha for induced drag proxy
    final inducedDrag = k * math.pow(alphaRadians * 5, 2);
    
    return cd0 + inducedDrag + flapDrag + gearDrag;
  }

  static Vector3 calculateLift(double airDensity, double velocitySq, double wingArea, double cl, Vector3 liftDirection) {
    if (velocitySq < 0.1) return Vector3.zero();
    final magnitude = 0.5 * airDensity * velocitySq * wingArea * cl;
    return liftDirection * magnitude;
  }

  static Vector3 calculateDrag(double airDensity, double velocitySq, double wingArea, double cd, Vector3 velocityNormalized) {
    if (velocitySq < 0.1) return Vector3.zero();
    final magnitude = 0.5 * airDensity * velocitySq * wingArea * cd;
    return -velocityNormalized * magnitude;
  }
}
