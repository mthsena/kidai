import '../configs/world_avatar_config.dart';

class WorldFootstepService {
  final List<double> _lowest = [double.infinity, double.infinity];
  final List<bool> _armed = [false, false];

  int update({
    required List<double> heights,
    required bool active,
  }) {
    if (!active) {
      reset();
      return 0;
    }
    int steps = 0;
    for (int foot = 0; foot < heights.length; foot++) {
      final double height = heights[foot];
      if (height < _lowest[foot]) {
        _lowest[foot] = height;
      }
      if (height > _lowest[foot] + WorldAvatarConfig.footLift) {
        _armed[foot] = true;
      }
      if (_armed[foot] && height < _lowest[foot] + WorldAvatarConfig.footContact) {
        _armed[foot] = false;
        steps += 1;
      }
    }
    return steps;
  }

  void reset() {
    for (int foot = 0; foot < _lowest.length; foot++) {
      _lowest[foot] = double.infinity;
      _armed[foot] = false;
    }
  }
}
