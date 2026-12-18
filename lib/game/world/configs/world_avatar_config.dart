import 'world_scene_config.dart';

abstract final class WorldAvatarConfig {
  static const double walkSpeed = 1.3;
  static const double runSpeed = 3.4;
  static const double backSpeed = 0.9;
  static const double keyboardTurnSpeed = 3;
  static const double cameraReturnRate = 5;
  static const int warmupFrames = 3;
  static const double groundAcceleration = 30;
  static const double groundDeceleration = 24;
  static const double airAcceleration = 1.5;
  static const double jumpBoostRatio = 1.4;
  static const double jumpPeakMeters = 0.8;
  static const double jumpAirSeconds = 0.6;
  static const double jumpLean = 0.12;
  static const double movingSpeed = 0.25;
  static const double minLocomotionTimeScale = 0.6;
  static const double stuckRatio = 0.1;
  static const double inputDeadZone = 0.15;
  static const double boundaryRadius = WorldSceneConfig.groundRadius - 1.5;
  static const double pondLimit = WorldSceneConfig.pondRadius + 0.6;
  static const double animationFadeSeconds = 0.2;
  static const double jumpTimeScale = 1.25;
  static const double jumpExitRatio = 0.8;
  static const double reducedMotionGestureRatio = 0.5;
  static const double footContact = 0.03;
  static const double footLift = 0.07;
}
