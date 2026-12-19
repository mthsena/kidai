import 'dart:io';

import 'package:flame_audio/flame_audio.dart';

import '../../log/services/log_service.dart';
import '../configs/audio_config.dart';
import 'audio_channel_service.dart';
import 'audio_effect_voices_service.dart';
import 'audio_engine_service.dart';

class AudioPlayersEngineService implements AudioEngineService {
  final LogService logService;
  final AudioCache _cache = AudioCache(prefix: AudioConfig.prefix);
  final Map<String, AudioEffectVoicesService> _effects = {};
  late final AudioChannelService _music = _channel(focus: AndroidAudioFocus.gain);
  late final AudioChannelService _ambience = _channel(focus: AndroidAudioFocus.none);

  AudioPlayersEngineService({
    required this.logService,
  });

  bool get _isAndroid {
    return Platform.isAndroid;
  }

  AudioContext _context({
    required AndroidAudioFocus focus,
    required AndroidContentType content,
  }) {
    return AudioContext(
      android: AudioContextAndroid(
        contentType: content,
        usageType: AndroidUsageType.game,
        audioFocus: focus,
      ),
    );
  }

  AudioChannelService _channel({
    required AndroidAudioFocus focus,
  }) {
    final AudioPlayer player = AudioPlayer();
    player.audioCache = _cache;
    if (_isAndroid) {
      player.setAudioContext(_context(focus: focus, content: AndroidContentType.music));
    }
    return AudioChannelService(player: player);
  }

  @override
  Future<void> preload({
    required List<String> paths,
  }) async {
    for (final String path in paths) {
      if (_effects.containsKey(path)) {
        continue;
      }
      try {
        _effects[path] = await AudioEffectVoicesService.create(
          path: path,
          voices: AudioConfig.effectVoices,
          cache: _cache,
          mode: _isAndroid ? PlayerMode.lowLatency : PlayerMode.mediaPlayer,
          context: _context(focus: AndroidAudioFocus.none, content: AndroidContentType.sonification),
          applyContext: _isAndroid,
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
    if (volume <= 0 || !_effects.containsKey(path)) {
      return;
    }
    _effects[path]!.play(volume: volume);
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
