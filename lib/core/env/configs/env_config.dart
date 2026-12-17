enum EnvMode {
  prod,
  stag;

  factory EnvMode.fromName(String name) {
    return values.firstWhere(
      (e) {
        return e.name == name;
      },
      orElse: () {
        return stag;
      },
    );
  }
}

abstract final class EnvConfig {
  static final appEnv = EnvMode.fromName(const String.fromEnvironment('APP_ENV'));
  static String get appTitle {
    return const String.fromEnvironment('APP_TITLE');
  }
}
