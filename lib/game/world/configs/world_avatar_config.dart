import '../../character/models/character_skin_model.dart';
import 'world_scene_config.dart';

abstract final class WorldAvatarConfig {
  static const CharacterSkin skin = CharacterSkin.boy01;
  static const double walkSpeed = 1.3;
  static const double runSpeed = 3.4;
  static const double turnSpeed = 10;
  static const double arriveDistance = 0.08;
  static const double stuckRatio = 0.1;
  static const double inputDeadZone = 0.15;
  static const double minCameraDistance = 0.001;
  static const double boundaryRadius = WorldSceneConfig.groundRadius - 1.5;
  static const double pondLimit = WorldSceneConfig.pondRadius + 0.6;
  static const double animationFadeSeconds = 0.2;
  static const double tapMaxTravel = 12;
  static const int tapMaxMilliseconds = 350;
  static const double markerInnerRadius = 0.2;
  static const double markerOuterRadius = 0.3;
  static const double markerHeight = 0.03;
}
