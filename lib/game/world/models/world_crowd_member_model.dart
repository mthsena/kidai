import 'package:three_js/three_js.dart' as three;

import '../../character/models/character_animator_model.dart';

final class WorldCrowdMemberModel {
  final three.Object3D model;
  final CharacterAnimatorModel animator;
  final double centerX;
  final double centerZ;
  final double radius;
  final double speed;
  double angle;

  WorldCrowdMemberModel({
    required this.model,
    required this.animator,
    required this.centerX,
    required this.centerZ,
    required this.radius,
    required this.speed,
    required this.angle,
  });
}
