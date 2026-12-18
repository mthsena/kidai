import '../configs/audio_config.dart';

enum AudioEffect {
  tap(paths: ['effects/tap.wav'], gain: 1),
  success(paths: ['effects/success.wav'], gain: 1),
  error(paths: ['effects/error.wav'], gain: 1),
  jump(paths: ['effects/jump.wav'], gain: 0.8),
  land(paths: ['effects/land.wav'], gain: 0.7),
  step(
    paths: [
      'effects/step_grass_0.wav',
      'effects/step_grass_1.wav',
      'effects/step_grass_2.wav',
      'effects/step_grass_3.wav',
      'effects/step_grass_4.wav',
    ],
    gain: AudioConfig.stepGain,
  );

  final List<String> paths;
  final double gain;

  const AudioEffect({
    required this.paths,
    required this.gain,
  });
}
