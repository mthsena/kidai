import 'dart:math' as math;

import '../../../core/render/models/render_orbit_model.dart';
import '../../../core/theme/configs/theme_palette_config.dart';

abstract final class WorldSceneConfig {
  static const double cameraFieldOfView = 45;
  static const double cameraNear = 0.1;
  static const double cameraFar = 200;
  static const double cameraOffsetY = 2.29;
  static const double cameraOffsetZ = 5.33;
  static const double cameraTargetHeight = 1.25;
  static const String nameplateBone = 'mixamorigHeadTop_End';
  static const List<String> footBones = ['mixamorigLeftFoot', 'mixamorigRightFoot'];
  static const double nameplateMinMove = 0.0005;
  static const double minimapMinMove = 0.05;
  static const double minimapMinTurn = 0.02;
  static const double cameraMinDistance = 3.4;
  static const double cameraMaxDistance = 7.4;
  static const double cameraMinPolarAngle = 0.35;
  static const double cameraMaxPolarAngle = 1.35;
  static const double cameraRotateSpeed = 0.9;
  static const double cameraZoomSpeed = 1.4;
  static const double cameraDampingFactor = 0.08;
  static const double cameraZoomSmoothing = 12;
  static const double shadowExtent = 22;
  static const double outlineThickness = 0.035;
  static const double outlineMaxRatio = 0.35;
  static const double fogNear = 30;
  static const double fogFar = 75;
  static const double contactShadowRadius = 0.42;
  static const int contactShadowSegments = 24;
  static const double contactShadowHeight = 0.02;
  static const double contactShadowOpacity = 0.4;
  static const double contactShadowMinScale = 0.55;
  static const double contactShadowLiftShrink = 0.6;
  static const int contactShadowTextureSize = 64;
  static const int contactShadowColor = ThemePaletteConfig.ink;
  static const double frameLimitTolerance = 0.9;
  static const double fpsPublishSeconds = 0.5;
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
  static const double avatarRotationY = math.pi;
  static double get avatarX {
    return avatarRadius * math.cos(avatarAngle);
  }

  static double get avatarZ {
    return avatarRadius * math.sin(avatarAngle);
  }

  static RenderOrbitModel get orbit {
    return RenderOrbitModel(
      targetX: avatarX,
      targetY: cameraTargetHeight,
      targetZ: avatarZ,
      offsetY: cameraOffsetY,
      offsetZ: cameraOffsetZ,
      fieldOfView: cameraFieldOfView,
      near: cameraNear,
      far: cameraFar,
      minDistance: cameraMinDistance,
      maxDistance: cameraMaxDistance,
      minPolarAngle: cameraMinPolarAngle,
      maxPolarAngle: cameraMaxPolarAngle,
      rotateSpeed: cameraRotateSpeed,
      zoomSpeed: cameraZoomSpeed,
      damping: false,
      dampingFactor: cameraDampingFactor,
      zoomSmoothing: cameraZoomSmoothing,
    );
  }
}
