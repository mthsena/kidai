enum SettingsQuality {
  automatic,
  low,
  medium,
  high,
  maximum,
  custom;

  static const List<SettingsQuality> levels = [
    SettingsQuality.low,
    SettingsQuality.medium,
    SettingsQuality.high,
    SettingsQuality.maximum,
  ];

  bool get isLevel {
    return levels.contains(this);
  }

  SettingsQuality get lower {
    final int index = levels.indexOf(this);
    if (index <= 0) {
      return this;
    }
    return levels[index - 1];
  }

  static SettingsQuality parse({
    required Object? value,
    required SettingsQuality fallback,
  }) {
    for (final SettingsQuality quality in values) {
      if (quality.name == value) {
        return quality;
      }
    }
    return fallback;
  }
}
