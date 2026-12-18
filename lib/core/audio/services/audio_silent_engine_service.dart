import 'audio_engine_service.dart';

class AudioSilentEngineService implements AudioEngineService {
  @override
  Future<void> preload({
    required List<String> paths,
  }) async {}

  @override
  Future<void> switchMusic({
    required String path,
    required double volume,
  }) async {}

  @override
  void setMusicVolume({
    required double volume,
  }) {}

  @override
  Future<void> switchAmbience({
    required String path,
    required double volume,
  }) async {}

  @override
  void setAmbienceVolume({
    required double volume,
  }) {}

  @override
  void playEffect({
    required String path,
    required double volume,
  }) {}

  @override
  Future<void> pause() async {}

  @override
  Future<void> resume() async {}
}
