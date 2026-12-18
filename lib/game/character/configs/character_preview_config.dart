import 'dart:math' as math;

import '../../../core/render/models/render_orbit_model.dart';

abstract final class CharacterPreviewConfig {
  static const double shadowExtent = 3;
  static const double stageZoom = 1.2;
  static const double dragRotation = 0.012;
  static const double modelRotationY = 0;
  static const double animationFadeSeconds = 0.25;
  static const RenderOrbitModel orbit = RenderOrbitModel(
    targetX: 0,
    targetY: 0.75,
    targetZ: 0,
    offsetY: 0.35,
    offsetZ: 3.65,
    fieldOfView: 40,
    near: 0.05,
    far: 60,
    minDistance: 0.9,
    maxDistance: 4,
    minPolarAngle: 0.2,
    maxPolarAngle: math.pi / 2,
    rotateSpeed: 0.7,
    zoomSpeed: 0.8,
    damping: true,
    dampingFactor: 0.08,
    zoomSmoothing: 12,
  );
}
