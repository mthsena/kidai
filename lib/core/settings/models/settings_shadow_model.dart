enum SettingsShadow {
  off,
  simple,
  soft;

  static SettingsShadow parse({
    required Object? value,
    required SettingsShadow fallback,
  }) {
    for (final SettingsShadow shadow in values) {
      if (shadow.name == value) {
        return shadow;
      }
    }
    return fallback;
  }
}
