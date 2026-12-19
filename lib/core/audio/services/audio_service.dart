import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../../log/services/log_service.dart';
import '../models/audio_ambience_model.dart';
import '../models/audio_effect_model.dart';
import '../models/audio_settings_model.dart';
import '../models/audio_track_model.dart';
import 'audio_engine_service.dart';
import 'audio_settings_storage_service.dart';

class AudioService {
  final AudioEngineService engine;
  final AudioSettingsStorageService storageService;
  final LogService logService;
  final math.Random random;
  final ValueNotifier<AudioSettingsModel> settings = ValueNotifier<AudioSettingsModel>(AudioSettingsModel.defaults);
  final Map<AudioEffect, int> _lastVariant = {};
  AudioTrack _track = AudioTrack.none;
  AudioAmbience _ambience = AudioAmbience.none;

  AudioService({
    required this.engine,
    required this.storageService,
    required this.logService,
    required this.random,
  });

  AudioTrack get track {
    return _track;
  }

  AudioAmbience get ambience {
    return _ambience;
  }

  Future<void> load() async {
    settings.value = await storageService.read();
    await engine.preload(
      paths: [
        for (final AudioEffect effect in AudioEffect.values) ...effect.paths,
      ],
    );
  }

  Future<void> music({
    required AudioTrack track,
  }) async {
    if (track == _track) {
      return;
    }
    _track = track;
    logService.send('audio_music track=${track.name}');
    await engine.switchMusic(path: track.path, volume: settings.value.finalMusic);
  }

  Future<void> ambienceTo({
    required AudioAmbience ambience,
  }) async {
    if (ambience == _ambience) {
      return;
    }
    _ambience = ambience;
    await engine.switchAmbience(path: ambience.path, volume: settings.value.finalAmbience);
  }

  void effect({
    required AudioEffect effect,
  }) {
    engine.playEffect(
      path: effect.paths[_variant(effect: effect)],
      volume: settings.value.finalEffects * effect.gain,
    );
  }

  int _variant({
    required AudioEffect effect,
  }) {
    if (effect.paths.length == 1) {
      return 0;
    }
    final int last = _lastVariant[effect] ?? -1;
    int next = random.nextInt(last < 0 ? effect.paths.length : effect.paths.length - 1);
    if (last >= 0 && next >= last) {
      next += 1;
    }
    _lastVariant[effect] = next;
    return next;
  }

  Future<void> change({
    required AudioSettingsModel next,
  }) async {
    settings.value = next;
    engine.setMusicVolume(volume: next.finalMusic);
    engine.setAmbienceVolume(volume: next.finalAmbience);
    await storageService.write(settings: next);
  }

  Future<void> pause() async {
    await engine.pause();
  }

  Future<void> resume() async {
    await engine.resume();
  }
}
