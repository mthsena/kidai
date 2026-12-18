enum AudioAmbience {
  none(path: ''),
  forest(path: 'ambience/forest.mp3');

  final String path;

  const AudioAmbience({
    required this.path,
  });
}
