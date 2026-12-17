import 'dart:math' as math;

abstract final class WorldSceneConfig {
  static const double cameraFieldOfView = 45;
  static const double cameraNear = 0.1;
  static const double cameraFar = 200;
  static const double cameraOffsetY = 2.8;
  static const double cameraOffsetZ = 6.5;
  static const double cameraTargetHeight = 0.9;
  static const double cameraMinDistance = 3;
  static const double cameraMaxDistance = 16;
  static const double cameraMinPolarAngle = 0.35;
  static const double cameraMaxPolarAngle = 1.35;
  static const double cameraRotateSpeed = 0.6;
  static const double cameraZoomSpeed = 0.8;
  static const double cameraDampingFactor = 0.08;
  static const double hemisphereIntensity = 0.55;
  static const double sunIntensity = 0.6;
  static const double sunX = 8;
  static const double sunY = 14;
  static const double sunZ = 6;
  static const double shadowMapSize = 2048;
  static const double shadowExtent = 22;
  static const double shadowNear = 1;
  static const double shadowFar = 60;
  static const double shadowBias = -0.0008;
  static const double shadowNormalBias = 0.04;
  static const double outlineThickness = 0.035;
  static const double outlineMaxRatio = 0.35;
  static const double fogNear = 30;
  static const double fogFar = 75;
  static const double groundRadius = 22;
  static const double groundThickness = 0.8;
  static const int groundSegments = 96;
  static const double pondRadius = 3.2;
  static const double pondHeight = 0.03;
  static const double pathInnerRadius = 4.4;
  static const double pathOuterRadius = 5.6;
  static const double pathHeight = 0.02;
  static const double avatarRadius = 5;
  static const double avatarAngle = math.pi / 2;
  static const double avatarScale = 0.85;
  static const double avatarRotationY = math.pi;
  static double get avatarX {
    return avatarRadius * math.cos(avatarAngle);
  }

  static double get avatarZ {
    return avatarRadius * math.sin(avatarAngle);
  }

  static const List<int> toonGradientSteps = [
    110,
    185,
    255,
  ];
}
