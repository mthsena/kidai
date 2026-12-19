enum SettingsHudAnchor {
  card,
  minimap;

  static SettingsHudAnchor parse({
    required Object? value,
    required SettingsHudAnchor fallback,
  }) {
    for (final SettingsHudAnchor item in values) {
      if (item.name == value) {
        return item;
      }
    }
    return fallback;
  }
}
