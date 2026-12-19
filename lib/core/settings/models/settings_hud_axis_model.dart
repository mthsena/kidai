enum SettingsHudAxis {
  horizontal,
  vertical;

  static SettingsHudAxis parse({
    required Object? value,
    required SettingsHudAxis fallback,
  }) {
    for (final SettingsHudAxis item in values) {
      if (item.name == value) {
        return item;
      }
    }
    return fallback;
  }
}
