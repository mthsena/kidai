import 'dart:math' as math;

import '../../../core/render/models/render_orbit_model.dart';
import '../../../core/theme/configs/theme_palette_config.dart';

abstract final class CharacterPreviewConfig {
  static const double groundRadius = 1.1;
  static const double groundHeight = 0.06;
  static const int groundSegments = 64;
  static const int groundColor = ThemePaletteConfig.grass;
  static const double shadowExtent = 3;
  static const double fogNear = 12;
  static const double fogFar = 40;
  static const int fogColor = ThemePaletteConfig.sky;
  static const double modelRotationY = 0;
  static const double animationFadeSeconds = 0.25;
  static const RenderOrbitModel orbit = RenderOrbitModel(
    targetX: 0,
    targetY: 0.82,
    targetZ: 0,
    offsetY: 0.35,
    offsetZ: 2.9,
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
