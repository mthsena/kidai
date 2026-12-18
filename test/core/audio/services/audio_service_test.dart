import 'dart:math' as math;

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skooland/core/audio/configs/audio_config.dart';
import 'package:skooland/core/audio/models/audio_ambience_model.dart';
import 'package:skooland/core/audio/models/audio_effect_model.dart';
import 'package:skooland/core/audio/models/audio_track_model.dart';
import 'package:skooland/core/audio/services/audio_engine_service.dart';
import 'package:skooland/core/audio/services/audio_service.dart';
import 'package:skooland/core/audio/services/audio_settings_storage_service.dart';
import 'package:skooland/core/log/services/log_service.dart';

class _FakeEngine implements AudioEngineService {
  final List<String> calls = [];

  @override
  Future<void> preload({required List<String> paths}) async {
    calls.add('preload ${paths.length}');
  }

  @override
  Future<void> switchMusic({required String path, required double volume}) async {
    calls.add('music $path $volume');
  }

  @override
  void setMusicVolume({required double volume}) {
    calls.add('musicVolume $volume');
  }

  @override
  Future<void> switchAmbience({required String path, required double volume}) async {
    calls.add('ambience $path $volume');
  }

  @override
  void setAmbienceVolume({required double volume}) {
    calls.add('ambienceVolume $volume');
  }

  @override
  void playEffect({required String path, required double volume}) {
    calls.add('effect $path $volume');
  }

  @override
  Future<void> pause() async {
    calls.add('pause');
  }

  @override
  Future<void> resume() async {
    calls.add('resume');
  }
}

void main() {
  late _FakeEngine engine;
  late AudioService service;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    engine = _FakeEngine();
    service = AudioService(
      engine: engine,
      storageService: AudioSettingsStorageService(storage: const FlutterSecureStorage(), logService: LogService()),
      logService: LogService(),
      random: math.Random(1),
    );
  });

  test('cada tela troca para a sua música, e repetir a mesma não reinicia', () async {
    await service.music(track: AudioTrack.login);
    await service.music(track: AudioTrack.login);
    await service.music(track: AudioTrack.character);
    expect(engine.calls, [
      'music ${AudioTrack.login.path} ${AudioConfig.defaultMusic}',
      'music ${AudioTrack.character.path} ${AudioConfig.defaultMusic}',
    ]);
    expect(AudioTrack.values.map((AudioTrack track) => track.path).toSet().length, AudioTrack.values.length);
  });

  test('os passos alternam as variações sem repetir a anterior', () {
    String last = '';
    for (int index = 0; index < 20; index++) {
      service.effect(effect: AudioEffect.step);
      final String path = engine.calls.last.split(' ')[1];
      expect(path, isNot(last));
      expect(AudioEffect.step.paths, contains(path));
      last = path;
    }
  });

  test('os volumes mudam na hora, ficam guardados e o ambiente segue os efeitos', () async {
    await service.ambienceTo(ambience: AudioAmbience.forest);
    await service.change(music: 0.2, effects: 0.4);
    expect(engine.calls, contains('musicVolume 0.2'));
    expect(engine.calls, contains('ambienceVolume ${0.4 * AudioConfig.ambienceGain}'));
    final AudioService reopened = AudioService(
      engine: _FakeEngine(),
      storageService: AudioSettingsStorageService(storage: const FlutterSecureStorage(), logService: LogService()),
      logService: LogService(),
      random: math.Random(1),
    );
    await reopened.load();
    expect(reopened.settings.value.music, 0.2);
    expect(reopened.settings.value.effects, 0.4);
  });

  test('efeitos com volume zerado não tocam nada audível', () async {
    await service.change(music: 0.5, effects: 0);
    service.effect(effect: AudioEffect.tap);
    expect(engine.calls.last, 'effect ${AudioEffect.tap.paths.first} 0.0');
  });
}
