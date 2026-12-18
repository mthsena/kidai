import '../../character/models/character_animation_model.dart';
import '../../character/models/character_jump_model.dart';
import '../configs/world_avatar_config.dart';

class WorldAvatarActionService {
  final List<double> _durations = List<double>.filled(CharacterAnimation.values.length, 0);
  CharacterJumpModel _jump = const CharacterJumpModel(peakMeters: 0, takeoffRatio: 0, landingRatio: 0);
  CharacterAnimation _animation = CharacterAnimation.idle;
  bool _inAction = false;
  double _elapsed = 0;
  double _actionLength = 0;
  double _takeoffTime = 0;
  double _landingTime = 0;
  double _startRatio = 0;
  bool _takeoffPending = false;
  bool _tookOff = false;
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

  bool get isAirborne {
    return isJumping && _elapsed >= _takeoffTime && _elapsed < _landingTime;
  }

  double get airProgress {
    if (!isAirborne) {
      return 0;
    }
    return (_elapsed - _takeoffTime) / WorldAvatarConfig.jumpAirSeconds;
  }

  double get jumpHeight {
    final double progress = airProgress;
    final double extra = WorldAvatarConfig.jumpPeakMeters - _jump.peakMeters;
    if (extra <= 0) {
      return 0;
    }
    return extra * 4 * progress * (1 - progress);
  }

  double get jumpTimeScale {
    if (!isAirborne) {
      return WorldAvatarConfig.jumpTimeScale;
    }
    final double airClip = (_jump.landingRatio - _jump.takeoffRatio) * _durations[CharacterAnimation.jump.index];
    return airClip / WorldAvatarConfig.jumpAirSeconds;
  }

  bool consumeTakeoff() {
    if (!_takeoffPending) {
      return false;
    }
    _takeoffPending = false;
    return true;
  }

  void configure({
    required Map<CharacterAnimation, double> durations,
    required CharacterJumpModel jump,
  }) {
    _durations.fillRange(0, _durations.length, 0);
    for (final MapEntry<CharacterAnimation, double> entry in durations.entries) {
      _durations[entry.key.index] = entry.value;
    }
    _jump = jump;
    _animation = CharacterAnimation.idle;
    _inAction = false;
    _elapsed = 0;
    _startRatio = 0;
    _takeoffPending = false;
    _tookOff = false;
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
    _tookOff = false;
    _takeoffPending = false;
    final bool jump = action == CharacterAnimation.jump;
    _startRatio = jump && moving ? _jump.takeoffRatio : 0;
    _takeoffTime = jump && !moving ? _clipSeconds(from: 0, to: _jump.takeoffRatio) : 0;
    _landingTime = _takeoffTime + WorldAvatarConfig.jumpAirSeconds;
    _actionLength = jump
        ? _landingTime + _clipSeconds(from: _jump.landingRatio, to: WorldAvatarConfig.jumpExitRatio)
        : _durations[action.index];
    _version++;
    _checkTakeoff();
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
      _checkTakeoff();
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

  void _checkTakeoff() {
    if (_tookOff || !isJumping || _elapsed < _takeoffTime) {
      return;
    }
    _tookOff = true;
    _takeoffPending = true;
  }

  double _clipSeconds({
    required double from,
    required double to,
  }) {
    return (to - from) * _durations[CharacterAnimation.jump.index] / WorldAvatarConfig.jumpTimeScale;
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
}
