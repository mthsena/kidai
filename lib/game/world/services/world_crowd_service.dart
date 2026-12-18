import 'dart:math' as math;

import 'package:three_js/three_js.dart' as three;

import '../../../core/preload/configs/preload_config.dart';
import '../../character/models/character_animation_model.dart';
import '../../character/models/character_animator_model.dart';
import '../../character/models/character_loaded_model.dart';
import '../../character/models/character_skin_model.dart';
import '../../character/services/character_animation_service.dart';
import '../../character/services/character_model_service.dart';
import '../configs/world_crowd_config.dart';
import '../models/world_crowd_member_model.dart';

class WorldCrowdService {
  static const List<CharacterAnimation> _moves = [
    CharacterAnimation.walk,
    CharacterAnimation.run,
    CharacterAnimation.dance,
    CharacterAnimation.idle,
  ];
  final CharacterModelService modelService;
  final CharacterAnimationService animationService;
  final List<WorldCrowdMemberModel> _members = [];
  bool _resizing = false;

  WorldCrowdService({
    required this.modelService,
    required this.animationService,
  });

  int get count {
    return _members.length;
  }

  bool get resizing {
    return _resizing;
  }

  int nextCount() {
    final int index = WorldCrowdConfig.counts.indexOf(count);
    return WorldCrowdConfig.counts[(index + 1) % WorldCrowdConfig.counts.length];
  }

  Future<void> resize({
    required three.Scene scene,
    required double centerX,
    required double centerZ,
    required int target,
  }) async {
    if (_resizing) {
      return;
    }
    _resizing = true;
    try {
      while (_members.length > target) {
        _remove(member: _members.removeLast());
      }
      while (_members.length < target) {
        _members.add(await _spawn(scene: scene, centerX: centerX, centerZ: centerZ, index: _members.length));
        await Future<void>.delayed(PreloadConfig.frameGap);
      }
    } finally {
      _resizing = false;
    }
  }

  Future<WorldCrowdMemberModel> _spawn({
    required three.Scene scene,
    required double centerX,
    required double centerZ,
    required int index,
  }) async {
    final CharacterSkin skin = CharacterSkin.values[index % CharacterSkin.values.length];
    final CharacterLoadedModel loaded = await modelService.load(skin: skin);
    final CharacterAnimatorModel animator = animationService.prepare(loaded: loaded);
    final CharacterAnimation move = _moves[index % _moves.length];
    animationService.play(
      animator: animator,
      animation: move,
      fadeSeconds: WorldCrowdConfig.fadeSeconds,
      timeScale: 1,
      startRatio: (index * 0.37) % 1,
    );
    final double speed = switch (move) {
      CharacterAnimation.walk => WorldCrowdConfig.walkSpeed,
      CharacterAnimation.run => WorldCrowdConfig.runSpeed,
      _ => 0,
    };
    final WorldCrowdMemberModel member = WorldCrowdMemberModel(
      model: loaded.scene,
      animator: animator,
      centerX: centerX,
      centerZ: centerZ,
      radius: WorldCrowdConfig.firstRadius + (index ~/ WorldCrowdConfig.perRing) * WorldCrowdConfig.radiusStep,
      speed: speed,
      angle: index * 2 * math.pi / WorldCrowdConfig.perRing + (index ~/ WorldCrowdConfig.perRing) * 0.6,
    );
    _place(member: member);
    scene.add(member.model);
    return member;
  }

  void update(double delta) {
    for (final WorldCrowdMemberModel member in _members) {
      if (member.speed > 0) {
        member.angle += member.speed * delta / member.radius;
      }
      _place(member: member);
      member.animator.mixer.update(delta);
    }
  }

  void _place({
    required WorldCrowdMemberModel member,
  }) {
    final double cos = math.cos(member.angle);
    final double sin = math.sin(member.angle);
    member.model.position.x = member.centerX + cos * member.radius;
    member.model.position.z = member.centerZ + sin * member.radius;
    member.model.rotation.y = member.speed > 0 ? math.atan2(-sin, cos) : math.atan2(-cos, -sin);
  }

  void _remove({
    required WorldCrowdMemberModel member,
  }) {
    animationService.stop(animator: member.animator);
    member.model.removeFromParent();
  }

  void dispose() {
    for (final WorldCrowdMemberModel member in _members) {
      _remove(member: member);
    }
    _members.clear();
  }
}
