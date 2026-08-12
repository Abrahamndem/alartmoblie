/// Application-wide constants.
class AppConstants {
  AppConstants._();

  // ─── App Info ───
  static const String appName = 'Alarttrade';
  static const String appTagline = '4H MA Scanner & Smart Watchlist';
  static const String appVersion = '1.0.0';

  // ─── API (will be configured per environment) ───
  static const String defaultBaseUrl =
      'https://alarttrade-alarttrade-ihgl6q-ac98e3-69-62-105-67.traefik.me/api/v1';

  // ─── Timeframe ───
  static const String scanTimeframe = '4h';
  static const int scanIntervalMinutes =
      5; // How often to check for new candles

  // ─── Supported Exchanges ───
  static const List<String> supportedExchanges = [
    'Binance Spot',
    'Binance Alpha',
    'BSC',
  ];

  // ─── Coin States ───
  static const String stateIdle = 'IDLE';
  static const String stateWaitingRed = 'WAITING_RED';
  static const String stateRedDetected = 'RED_DETECTED';
  static const String stateSetupPhase = 'SETUP_PHASE';
  static const String stateSignalActive = 'SIGNAL_ACTIVE';

  // ─── Animation Durations ───
  static const Duration animFast = Duration(milliseconds: 200);
  static const Duration animMedium = Duration(milliseconds: 350);
  static const Duration animSlow = Duration(milliseconds: 500);
}
