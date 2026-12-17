import 'dart:math' as math;

abstract final class WorldLayoutConfig {
  static const int seed = 2026;
  static const int treeCount = 22;
  static const double treeMinRadius = 10;
  static const double treeMaxRadius = 19;
  static const double treeMinScale = 0.85;
  static const double treeMaxScale = 1.3;
  static const double cameraCorridorHalfAngle = math.pi / 9;
  static const int bushCount = 12;
  static const double bushMinRadius = 6.6;
  static const double bushMaxRadius = 8.6;
  static const double bushMinScale = 0.7;
  static const double bushMaxScale = 1.15;
  static const int rockCount = 10;
  static const double rockMinRadius = 3.3;
  static const double rockMaxRadius = 3.6;
  static const double rockMinScale = 0.3;
  static const double rockMaxScale = 0.55;
  static const int flowerPatchCount = 6;
  static const int flowersPerPatch = 5;
  static const double flowerPatchMinRadius = 6.6;
  static const double flowerPatchMaxRadius = 9;
  static const double flowerPatchSpread = 0.6;
  static const double flowerMinScale = 0.8;
  static const double flowerMaxScale = 1.2;
  static const double benchRadius = 6.3;
  static const List<double> benchAngles = [
    math.pi / 3,
    math.pi * 4 / 3,
  ];
  static const double lampRadius = 6.2;
  static const List<double> lampAngles = [
    math.pi * 5 / 6,
    math.pi * 11 / 6,
  ];
}
