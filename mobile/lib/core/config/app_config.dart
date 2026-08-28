class AppConfig {
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8000',
  );

  static const String wsBaseUrl = String.fromEnvironment(
    'WS_BASE_URL',
    defaultValue: 'ws://10.0.2.2:8000',
  );

  static const String mapStyleUrl =
      'https://tiles.openfreemap.org/styles/liberty';

  static const String googleServerClientId = String.fromEnvironment(
    'GOOGLE_SERVER_CLIENT_ID',
    defaultValue: '',
  );

  static const int locationIntervalUrbanMs = 5000;
  static const int locationIntervalHighwayMs = 10000;
  static const double highwaySpeedThresholdMps = 15.0;
  static const int locationQueueMaxSize = 50;
  static const double maneuverAnnounceFarM = 500;
  static const double maneuverAnnounceNearM = 100;
}
