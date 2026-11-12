enum AppEnvironment {
  dev,
  staging,
  prod;

  static AppEnvironment fromName(String? name) => switch (name) {
    'staging' => AppEnvironment.staging,
    'prod' => AppEnvironment.prod,
    _ => AppEnvironment.dev,
  };

  bool get isDev => this == AppEnvironment.dev;
  bool get isProd => this == AppEnvironment.prod;
}
