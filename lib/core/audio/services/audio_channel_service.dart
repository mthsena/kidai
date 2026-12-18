import 'package:flame_audio/flame_audio.dart';

import '../configs/audio_config.dart';

class AudioChannelService {
  final AudioPlayer player;
  String _path = '';
  double _level = 0;
  double _target = 0;
  bool _fading = false;
  int _generation = 0;

  AudioChannelService({
    required this.player,
  });

  String get path {
    return _path;
  }

  Future<void> switchTo({
    required String path,
    required double volume,
  }) async {
    final int generation = ++_generation;
    _target = volume;
    if (path == _path) {
      await _ramp(generation: generation, toTarget: true, duration: AudioConfig.fadeIn);
      return;
    }
    if (_path.isNotEmpty) {
      await _ramp(generation: generation, toTarget: false, duration: AudioConfig.fadeOut);
      if (generation != _generation) {
        return;
      }
      await player.stop();
    }
    _path = path;
    if (path.isEmpty) {
      return;
    }
    _level = 0;
    await player.setReleaseMode(ReleaseMode.loop);
    await player.play(AssetSource(path), volume: 0);
    await _ramp(generation: generation, toTarget: true, duration: AudioConfig.fadeIn);
  }

  void setVolume({
    required double volume,
  }) {
    _target = volume;
    if (_fading || _path.isEmpty) {
      return;
    }
    _level = volume;
    player.setVolume(volume);
  }

  Future<void> _ramp({
    required int generation,
    required bool toTarget,
    required Duration duration,
  }) async {
    final double from = _level;
    _fading = true;
    for (int step = 1; step <= AudioConfig.fadeSteps; step++) {
      await Future<void>.delayed(duration ~/ AudioConfig.fadeSteps);
      if (generation != _generation) {
        return;
      }
      final double to = toTarget ? _target : 0;
      _level = from + (to - from) * step / AudioConfig.fadeSteps;
      await player.setVolume(_level);
    }
    _fading = false;
  }

  Future<void> pause() async {
    if (_path.isEmpty) {
      return;
    }
    await player.pause();
  }

  Future<void> resume() async {
    if (_path.isEmpty) {
      return;
    }
    await player.resume();
  }
}
