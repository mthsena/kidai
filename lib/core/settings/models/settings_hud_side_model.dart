enum SettingsHudSide {
  left,
  right;

  static SettingsHudSide parse({
    required Object? value,
    required SettingsHudSide fallback,
  }) {
    for (final SettingsHudSide item in values) {
      if (item.name == value) {
        return item;
      }
    }
    return fallback;
  }
}
