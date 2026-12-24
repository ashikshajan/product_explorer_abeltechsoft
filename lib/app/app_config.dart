enum Environment { dev, staging, production }

// Settings for each environment. Don't put secrets here.
// DummyJSON has only one host, so the base URL is the same for now.
class AppConfigurations {
  static const dev = AppConfiguration(
    environment: Environment.dev,
    appName: 'Product Explorer - DEV',
    baseUrl: 'https://dummyjson.com',
    enableLogs: true,
  );

  static const staging = AppConfiguration(
    environment: Environment.staging,
    appName: 'Product Explorer - STAGING',
    baseUrl: 'https://dummyjson.com',
    enableLogs: true,
  );

  static const production = AppConfiguration(
    environment: Environment.production,
    appName: 'Product Explorer',
    baseUrl: 'https://dummyjson.com',
    enableLogs: false,
  );
}

class AppConfiguration {
  const AppConfiguration({
    required this.environment,
    required this.appName,
    required this.baseUrl,
    required this.enableLogs,
  });

  final Environment environment;
  final String appName;
  final String baseUrl;
  final bool enableLogs;
}
