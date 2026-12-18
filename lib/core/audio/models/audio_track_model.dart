enum AudioTrack {
  none(path: ''),
  loading(path: 'music/loading.mp3'),
  login(path: 'music/login.mp3'),
  character(path: 'music/character.mp3'),
  map(path: 'music/map.mp3');

  final String path;

  const AudioTrack({
    required this.path,
  });
}
