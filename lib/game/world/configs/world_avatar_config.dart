import '../../character/models/character_skin_model.dart';
import 'world_scene_config.dart';

abstract final class WorldAvatarConfig {
  static const CharacterSkin skin = CharacterSkin.boy01;
  static const double walkSpeed = 1.3;
  static const double runSpeed = 3.4;
  static const double turnSpeed = 10;
  static const double keyboardTurnSpeed = 3;
  static const double quickTurnSpeed = 18.5;
  static const double turnTolerance = 0.001;
  static const double cameraReturnRate = 5;
  static const int warmupFrames = 3;
  static const double groundAcceleration = 30;
  static const double groundDeceleration = 24;
  static const double airAcceleration = 1.5;
  static const double jumpBoost = 1.2;
  static const double movingSpeed = 0.25;
  static const double movingJumpStartRatio = 0.34;
  static const double jumpLandingRatio = 0.6;
  static const double minLocomotionTimeScale = 0.6;
  static const double arriveDistance = 0.08;
  static const double stuckRatio = 0.1;
  static const double inputDeadZone = 0.15;
  static const double boundaryRadius = WorldSceneConfig.groundRadius - 1.5;
  static const double pondLimit = WorldSceneConfig.pondRadius + 0.6;
  static const double animationFadeSeconds = 0.2;
  static const double jumpTimeScale = 1.25;
  static const double jumpExitRatio = 0.8;
  static const double reducedMotionGestureRatio = 0.5;
  static const double tapMaxTravel = 12;
  static const int tapMaxMilliseconds = 350;
  static const double markerInnerRadius = 0.2;
  static const double markerOuterRadius = 0.3;
  static const double markerHeight = 0.03;
}
