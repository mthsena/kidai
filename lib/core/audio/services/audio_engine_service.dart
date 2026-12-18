abstract class AudioEngineService {
  Future<void> preload({
    required List<String> paths,
  });

  Future<void> switchMusic({
    required String path,
    required double volume,
  });

  void setMusicVolume({
    required double volume,
  });

  Future<void> switchAmbience({
    required String path,
    required double volume,
  });

  void setAmbienceVolume({
    required double volume,
  });

  void playEffect({
    required String path,
    required double volume,
  });

  Future<void> pause();

  Future<void> resume();
}
