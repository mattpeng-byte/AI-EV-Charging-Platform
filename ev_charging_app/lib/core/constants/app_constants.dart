class AppConstants {
  // API
  static const String baseUrl = 'https://api.ev-charging.tw/v1';
  static const Duration apiTimeout = Duration(seconds: 10);

  // Map
  static const double defaultLatitude = 25.0330;
  static const double defaultLongitude = 121.5654;
  static const double defaultZoom = 14.0;
  static const double searchRadiusKm = 5.0;

  // Charging
  static const int queuePredictionMinutes = 60;
  static const int minChargingAlertSoc = 20;

  // Ads
  static const int adTriggerChargingMinutes = 30;

  // Cache
  static const Duration mapCacheDuration = Duration(hours: 1);
  static const Duration stationCacheDuration = Duration(minutes: 5);

  // Pagination
  static const int pageSize = 20;

  // Payment
  static const String linePayChannelId = 'YOUR_LINE_PAY_CHANNEL_ID';
}
