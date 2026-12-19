import 'package:flame_audio/flame_audio.dart';

class AudioEffectVoicesService {
  final List<AudioPlayer> players;
  int _next = 0;

  AudioEffectVoicesService({
    required this.players,
  });

  static Future<AudioEffectVoicesService> create({
    required String path,
    required int voices,
    required AudioCache cache,
    required PlayerMode mode,
    required AudioContext context,
    required bool applyContext,
  }) async {
    final List<AudioPlayer> players = [];
    for (int voice = 0; voice < voices; voice++) {
      final AudioPlayer player = AudioPlayer();
      player.audioCache = cache;
      await player.setPlayerMode(mode);
      if (applyContext) {
        await player.setAudioContext(context);
      }
      await player.setReleaseMode(ReleaseMode.stop);
      await player.setSource(AssetSource(path));
      players.add(player);
    }
    return AudioEffectVoicesService(players: players);
  }

  void play({
    required double volume,
  }) {
    final AudioPlayer player = players[_next];
    _next = (_next + 1) % players.length;
    player.stop();
    player.setVolume(volume);
    player.resume();
  }
}
