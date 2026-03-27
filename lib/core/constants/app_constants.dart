class AppConstants {
  static const String packageName = 'com.example.health_connect';
  static const String firstCommitHash =
      '6b8051cc17253ba2865eadc10d80e1d4ca1525f0';
  static const String kSalt =
      'c6a697242155745e726ff31e867c8040a9d780263df94b94d8cba310a669f97f';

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
