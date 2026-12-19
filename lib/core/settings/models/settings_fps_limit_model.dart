enum SettingsFpsLimit {
  fps30(fps: 30),
  fps60(fps: 60),
  unlimited(fps: 0);

  final int fps;

  const SettingsFpsLimit({
    required this.fps,
  });

  static SettingsFpsLimit parse({
    required Object? value,
    required SettingsFpsLimit fallback,
  }) {
    for (final SettingsFpsLimit limit in values) {
      if (limit.name == value) {
        return limit;
      }
    }
    return fallback;
  }
}
