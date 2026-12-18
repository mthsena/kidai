import 'package:flame_audio/flame_audio.dart';

import '../../log/services/log_service.dart';
import '../configs/audio_config.dart';
import 'audio_channel_service.dart';
import 'audio_engine_service.dart';

class AudioPlayersEngineService implements AudioEngineService {
  final LogService logService;
  final AudioCache _cache = AudioCache(prefix: AudioConfig.prefix);
  final Map<String, AudioPool> _pools = {};
  late final AudioChannelService _music = _channel();
  late final AudioChannelService _ambience = _channel();

  AudioPlayersEngineService({
    required this.logService,
  });

  AudioChannelService _channel() {
    final AudioPlayer player = AudioPlayer();
    player.audioCache = _cache;
    return AudioChannelService(player: player);
  }

  @override
  Future<void> preload({
    required List<String> paths,
  }) async {
    for (final String path in paths) {
      if (_pools.containsKey(path)) {
        continue;
      }
      try {
        _pools[path] = await AudioPool.create(
          source: AssetSource(path),
          maxPlayers: AudioConfig.poolSize,
          audioCache: _cache,
        );
      } on Exception catch (error) {
        logService.send('audio_preload_failed path=$path error=$error');
      }
    }
  }

  @override
  Future<void> switchMusic({
    required String path,
    required double volume,
  }) async {
    try {
      await _music.switchTo(path: path, volume: volume);
    } on Exception catch (error) {
      logService.send('audio_music_failed path=$path error=$error');
    }
  }

  @override
  void setMusicVolume({
    required double volume,
  }) {
    _music.setVolume(volume: volume);
  }

  @override
  Future<void> switchAmbience({
    required String path,
    required double volume,
  }) async {
    try {
      await _ambience.switchTo(path: path, volume: volume);
    } on Exception catch (error) {
      logService.send('audio_ambience_failed path=$path error=$error');
    }
  }

  @override
  void setAmbienceVolume({
    required double volume,
  }) {
    _ambience.setVolume(volume: volume);
  }

  @override
  void playEffect({
    required String path,
    required double volume,
  }) {
    if (volume <= 0 || !_pools.containsKey(path)) {
      return;
    }
    _pools[path]!.start(volume: volume);
  }

  @override
  Future<void> pause() async {
    await _music.pause();
    await _ambience.pause();
  }

  @override
  Future<void> resume() async {
    await _music.resume();
    await _ambience.resume();
  }
}
