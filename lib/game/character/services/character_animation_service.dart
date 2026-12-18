import 'package:three_js/three_js.dart' as three;

import '../models/character_animation_model.dart';
import '../models/character_animator_model.dart';
import '../models/character_loaded_model.dart';

class CharacterAnimationService {
  CharacterAnimatorModel prepare({
    required CharacterLoadedModel loaded,
  }) {
    final three.AnimationMixer mixer = three.AnimationMixer(loaded.scene);
    final Map<String, three.AnimationAction> actions = {};
    for (final three.AnimationClip clip in loaded.clips) {
      final three.AnimationAction? action = mixer.clipAction(clip);
      if (action != null) {
        actions[clip.name] = action;
      }
    }
    return CharacterAnimatorModel(mixer: mixer, actions: actions);
  }

  bool play({
    required CharacterAnimatorModel animator,
    required CharacterAnimation animation,
    required double fadeSeconds,
  }) {
    final three.AnimationAction? next = animator.actions[animation.clipName];
    if (next == null) {
      return false;
    }
    final three.AnimationAction? current = animator.current;
    next.reset();
    next.setLoop(animation.loops ? three.LoopRepeat : three.LoopOnce, animation.loops ? double.maxFinite.toInt() : 1);
    next.clampWhenFinished = !animation.loops;
    next.play();
    if (current != null && current != next) {
      current.crossFadeTo(next, fadeSeconds, false);
    }
    animator.current = next;
    return true;
  }

  void stop({
    required CharacterAnimatorModel animator,
  }) {
    animator.mixer.stopAllAction();
    animator.current = null;
  }
}
