import 'dart:math' as math;

import '../configs/world_tour_config.dart';
import '../models/world_tour_segment_model.dart';

class WorldAvatarTourService {
  final List<WorldTourSegmentModel> _segments = WorldTourConfig.segments;
  int _index = -1;
  double _elapsed = 0;
  double _throttle = 0;
  double _turn = 0;
  bool _running = false;

  bool get isActive {
    return _index >= 0;
  }

  int get segmentIndex {
    return _index;
  }

  double get throttle {
    return _throttle;
  }

  double get turn {
    return _turn;
  }

  bool get running {
    return _running;
  }

  void start() {
    _index = 0;
    _elapsed = 0;
  }

  void stop() {
    _index = -1;
    _throttle = 0;
    _turn = 0;
    _running = false;
  }

  void update({
    required double delta,
    required double heading,
  }) {
    if (!isActive) {
      return;
    }
    _elapsed += delta;
    while (_elapsed >= _segments[_index].seconds) {
      _elapsed -= _segments[_index].seconds;
      _index++;
      if (_index >= _segments.length) {
        stop();
        return;
      }
    }
    final WorldTourSegmentModel segment = _segments[_index];
    _running = segment.running;
    switch (segment.kind) {
      case WorldTourSegmentKind.steer:
        final double target = segment.headingDegrees * math.pi / 180;
        final double difference = math.atan2(math.sin(target - heading), math.cos(target - heading));
        _throttle = 1;
        _turn = (-difference * WorldTourConfig.steerGain).clamp(-1, 1);
      case WorldTourSegmentKind.curve:
        _throttle = 1;
        _turn = WorldTourConfig.curveTurn;
      case WorldTourSegmentKind.pause:
        _throttle = 0;
        _turn = 0;
    }
  }
}
