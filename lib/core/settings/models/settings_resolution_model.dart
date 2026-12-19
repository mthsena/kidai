enum SettingsResolution {
  p540(height: 540),
  p720(height: 720),
  p900(height: 900),
  p1080(height: 1080),
  native(height: 0);

  final double height;

  const SettingsResolution({
    required this.height,
  });

  static SettingsResolution parse({
    required Object? value,
    required SettingsResolution fallback,
  }) {
    for (final SettingsResolution resolution in values) {
      if (resolution.name == value) {
        return resolution;
      }
    }
    return fallback;
  }
}
