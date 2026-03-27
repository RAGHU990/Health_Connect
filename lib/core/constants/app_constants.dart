class AppConstants {
  static const String packageName = 'com.example.health_connect';
  static const String firstCommitHash =
      'b8207b2aa61ef63bf83925d0c86109578b7e5967';
  static const String kSalt =
      '06efe021ea59ed6d968da03a99098ab1f87243052766ddc8b32583559a0d3896';

  static const String healthEventChannelName =
      'com.example.health_connect/health_stream';
  static const String systemChannelName = 'com.example.health_connect/system';
  static const int healthPollIntervalSeconds = 5;
  static const int seenIdsCap = 10000;
  static const int stepsWindowMinutes = 60;
  static const int heartRateWindowMinutes = 60;
  static const int stepsBuckets = 30;
  static const int heartRateMaxPoints = 180;
}
