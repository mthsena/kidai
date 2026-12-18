import 'dart:typed_data';

import '../configs/world_performance_config.dart';
import '../models/world_performance_model.dart';

class WorldPerformanceService {
  final Float64List _frames = Float64List(WorldPerformanceConfig.windowFrames);
  final Float64List _sorted = Float64List(WorldPerformanceConfig.windowFrames);
  int _count = 0;
  int _next = 0;

  int get sampleCount {
    return _count;
  }

  void record({
    required double deltaSeconds,
  }) {
    if (deltaSeconds <= 0 || deltaSeconds > WorldPerformanceConfig.maxSampleSeconds) {
      return;
    }
    _frames[_next] = deltaSeconds * 1000;
    _next = (_next + 1) % _frames.length;
    if (_count < _frames.length) {
      _count++;
    }
  }

  WorldPerformanceModel snapshot({
    required int drawCalls,
    required int triangles,
    required int geometries,
    required int textures,
    required int characters,
    required double memoryMb,
  }) {
    if (_count == 0) {
      return WorldPerformanceModel.empty;
    }
    double total = 0;
    for (int index = 0; index < _count; index++) {
      _sorted[index] = _frames[index];
      total += _frames[index];
    }
    final Float64List window = Float64List.sublistView(_sorted, 0, _count)..sort();
    final double average = total / _count;
    final int p95Index = ((_count - 1) * 0.95).round();
    return WorldPerformanceModel(
      fps: average > 0 ? 1000 / average : 0,
      averageMs: average,
      p95Ms: window[p95Index],
      worstMs: window[_count - 1],
      drawCalls: drawCalls,
      triangles: triangles,
      geometries: geometries,
      textures: textures,
      characters: characters,
      memoryMb: memoryMb,
    );
  }

  void reset() {
    _count = 0;
    _next = 0;
  }
}
