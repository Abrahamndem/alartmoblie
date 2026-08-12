/// Coin signal state — mirrors the sequential trading criteria state machine.
enum CoinSignalState {
  /// Coin is on the watchlist but not yet being tracked.
  idle,

  /// Waiting for the first Red GCDW to appear.
  waitingRed,

  /// Red GCDW has been detected; monitoring for Red → Green transition.
  redDetected,

  /// Green GCDW confirmed after Red; waiting for SAR + Ichimoku overlap.
  setupPhase,

  /// Waiting for Parabolic SAR dot to overlap the Ichimoku cloud
  waitingSar,

  /// All criteria met — signal is active.
  signalActive,
}

/// Data model for a coin on the user's watchlist.
class WatchlistCoin {
  final String symbol;
  final String exchange;
  final CoinSignalState state;
  final DateTime? signalTime;
  final double? qualityScore;
  final List<String> criteriaIds;

  // ─── Real Market Data ───
  final double? price;
  final double? priceChangePct;
  final double? volume24h;
  final double? quoteVolume24h;
  final double? high24h;
  final double? low24h;
  final int? trades24h;
  final List<double> sparklineData;

  const WatchlistCoin({
    required this.symbol,
    required this.exchange,
    this.state = CoinSignalState.idle,
    this.signalTime,
    this.qualityScore,
    this.price,
    this.priceChangePct,
    this.volume24h,
    this.quoteVolume24h,
    this.high24h,
    this.low24h,
    this.trades24h,
    this.criteriaIds = const ['gcdw_sar_cloud'],
    this.sparklineData = const [],
  });

  WatchlistCoin copyWith({
    String? symbol,
    String? exchange,
    CoinSignalState? state,
    DateTime? signalTime,
    double? qualityScore,
    double? price,
    double? priceChangePct,
    double? volume24h,
    double? quoteVolume24h,
    double? high24h,
    double? low24h,
    int? trades24h,
    List<String>? criteriaIds,
    List<double>? sparklineData,
  }) {
    return WatchlistCoin(
      symbol: symbol ?? this.symbol,
      exchange: exchange ?? this.exchange,
      state: state ?? this.state,
      signalTime: signalTime ?? this.signalTime,
      qualityScore: qualityScore ?? this.qualityScore,
      price: price ?? this.price,
      priceChangePct: priceChangePct ?? this.priceChangePct,
      volume24h: volume24h ?? this.volume24h,
      quoteVolume24h: quoteVolume24h ?? this.quoteVolume24h,
      high24h: high24h ?? this.high24h,
      low24h: low24h ?? this.low24h,
      trades24h: trades24h ?? this.trades24h,
      criteriaIds: criteriaIds ?? this.criteriaIds,
      sparklineData: sparklineData ?? this.sparklineData,
    );
  }

  /// Whether this coin currently has an active trading signal.
  bool get hasActiveSignal => state == CoinSignalState.signalActive;

  /// Whether this coin is currently being monitored (not idle).
  bool get isBeingMonitored => state != CoinSignalState.idle;

  /// Formatted price string
  String get formattedPrice {
    if (price == null) return '--';
    if (price! >= 1000) return '\$${price!.toStringAsFixed(2)}';
    if (price! >= 1) return '\$${price!.toStringAsFixed(4)}';
    if (price! >= 0.001) return '\$${price!.toStringAsFixed(6)}';
    return '\$${price!.toStringAsFixed(8)}';
  }

  /// Formatted change string
  String get formattedChange {
    if (priceChangePct == null) return '--';
    final sign = priceChangePct! >= 0 ? '+' : '';
    return '$sign${priceChangePct!.toStringAsFixed(2)}%';
  }

  /// Whether price change is positive
  bool get isPositiveChange => (priceChangePct ?? 0) >= 0;

  /// Formatted volume string using compact notations or commas
  String get formattedVolume {
    if (volume24h == null) return '--';
    return '\$${formatLargeNumber(volume24h!)}';
  }

  /// Helper to format large numbers with commas or K/M/B suffixes
  static String formatLargeNumber(double number) {
    if (number >= 1e9) {
      return '${(number / 1e9).toStringAsFixed(2)}B';
    } else if (number >= 1e6) {
      return '${(number / 1e6).toStringAsFixed(2)}M';
    } else if (number >= 1e3) {
      return '${(number / 1e3).toStringAsFixed(2)}K';
    } else if (number < 1 && number > 0) {
      return number.toStringAsFixed(6);
    } else {
      // Add commas for smaller numbers
      final str = number.toStringAsFixed(2);
      final parts = str.split('.');
      final reg = RegExp(r'\B(?=(\d{3})+(?!\d))');
      parts[0] = parts[0].replaceAll(reg, ',');
      return parts.join('.');
    }
  }
}
