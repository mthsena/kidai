import '../../character/models/character_animation_model.dart';
import '../configs/world_avatar_config.dart';

class WorldAvatarActionService {
  final List<double> _durations = List<double>.filled(CharacterAnimation.values.length, 0);
  CharacterAnimation _animation = CharacterAnimation.idle;
  bool _inAction = false;
  double _elapsed = 0;
  double _actionLength = 0;
  double _landingTime = 0;
  double _startRatio = 0;
  int _version = 0;

  CharacterAnimation get animation {
    return _animation;
  }

  int get version {
    return _version;
  }

  double get startRatio {
    return _startRatio;
  }

  bool get isJumping {
    return _inAction && _animation == CharacterAnimation.jump;
  }

  void configure({
    required Map<CharacterAnimation, double> durations,
  }) {
    _durations.fillRange(0, _durations.length, 0);
    for (final MapEntry<CharacterAnimation, double> entry in durations.entries) {
      _durations[entry.key.index] = entry.value;
    }
    _animation = CharacterAnimation.idle;
    _inAction = false;
    _elapsed = 0;
    _startRatio = 0;
    _version++;
  }

  bool request({
    required CharacterAnimation action,
    required bool moving,
  }) {
    if (!action.isAction) {
      return false;
    }
    if (action.isGesture && moving) {
      return false;
    }
    if (_inAction && _animation == CharacterAnimation.jump) {
      return false;
    }
    _animation = action;
    _inAction = true;
    _elapsed = 0;
    _startRatio = action == CharacterAnimation.jump && moving ? WorldAvatarConfig.movingJumpStartRatio : 0;
    _actionLength = _lengthOf(action: action);
    _landingTime =
        _durations[action.index] * (WorldAvatarConfig.jumpLandingRatio - _startRatio) / WorldAvatarConfig.jumpTimeScale;
    _version++;
    return true;
  }

  void update({
    required double delta,
    required bool moving,
    required bool steering,
    required bool running,
  }) {
    if (_inAction) {
      _elapsed += delta;
      final bool interrupted = _animation.isGesture && steering;
      final bool landedMoving = _animation == CharacterAnimation.jump && moving && _elapsed >= _landingTime;
      final bool finished = landedMoving || (!_animation.loops && _elapsed >= _actionLength);
      if (!interrupted && !finished) {
        return;
      }
      _inAction = false;
      _animation = _locomotion(moving: moving, running: running);
      _version++;
      return;
    }
    final CharacterAnimation next = _locomotion(moving: moving, running: running);
    if (next == _animation) {
      return;
    }
    _animation = next;
    _version++;
  }

  CharacterAnimation _locomotion({
    required bool moving,
    required bool running,
  }) {
    if (!moving) {
      return CharacterAnimation.idle;
    }
    return running ? CharacterAnimation.run : CharacterAnimation.walk;
  }

  double _lengthOf({
    required CharacterAnimation action,
  }) {
    final double duration = _durations[action.index];
    if (action == CharacterAnimation.jump) {
      return duration * (WorldAvatarConfig.jumpExitRatio - _startRatio) / WorldAvatarConfig.jumpTimeScale;
    }
    return duration;
  }
}
