import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import '../models/watchlist_coin.dart';
import '../models/quality_report.dart';
import '../../../core/network/api_service.dart';

/// Represents the loading/error state of the watchlist.
enum WatchlistStatus { loading, loaded, error }

class WatchlistState {
  final List<WatchlistCoin> coins;
  final WatchlistStatus status;
  final String? errorMessage;

  const WatchlistState({
    this.coins = const [],
    this.status = WatchlistStatus.loading,
    this.errorMessage,
  });

  WatchlistState copyWith({
    List<WatchlistCoin>? coins,
    WatchlistStatus? status,
    String? errorMessage,
  }) {
    return WatchlistState(
      coins: coins ?? this.coins,
      status: status ?? this.status,
      errorMessage: errorMessage,
    );
  }
}

/// Watchlist state notifier — manages the coin list, signal states, caching, and WebSocket.
class WatchlistNotifier extends StateNotifier<WatchlistState> {
  WebSocketChannel? _wsChannel;
  StreamSubscription? _wsSubscription;
  Timer? _reconnectTimer;
  Timer? _pingTimer;
  bool _disposed = false;

  WatchlistNotifier() : super(const WatchlistState()) {
    _loadCachedWatchlist();
    refresh();
    _connectToBackendWebSocket();
  }

  // ─── Local cache ───

  Future<void> _loadCachedWatchlist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cached = prefs.getString('cached_watchlist');
      if (cached != null) {
        final items = jsonDecode(cached) as List;
        final coins = items.map((item) => _mapToCoin(item)).toList();
        if (coins.isNotEmpty && state.status == WatchlistStatus.loading) {
          state = state.copyWith(coins: coins, status: WatchlistStatus.loaded);
        }
      }
    } catch (e) {
      if (kDebugMode) print('Cache load error: $e');
    }
  }

  Future<void> _saveToCache(List<Map<String, dynamic>> rawData) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('cached_watchlist', jsonEncode(rawData));
    } catch (e) {
      if (kDebugMode) print('Cache save error: $e');
    }
  }

  // ─── Backend WebSocket ───

  void _connectToBackendWebSocket() {
    if (_disposed) return;

    try {
      // Derive WS URL from the API URL
      final apiUrl = const String.fromEnvironment(
        'API_URL',
        defaultValue:
            'https://alarttrade.instructionss.com/api/v1',
      );

      // Convert https://host/api/v1 → wss://host/ws/watchlist
      final uri = Uri.parse(apiUrl);
      final wsScheme = uri.scheme == 'https' ? 'wss' : 'ws';
      final wsUrl =
          '$wsScheme://${uri.host}${uri.hasPort ? ':${uri.port}' : ''}/ws/watchlist';

      _wsChannel = WebSocketChannel.connect(Uri.parse(wsUrl));

      _wsSubscription = _wsChannel!.stream.listen(
        (message) {
          _handleWsMessage(message);
        },
        onError: (error) {
          if (kDebugMode) print('Backend WS error: $error');
          _scheduleReconnect();
        },
        onDone: () {
          if (kDebugMode) print('Backend WS closed');
          _scheduleReconnect();
        },
      );

      // Send ping every 30 seconds to keep alive
      _pingTimer?.cancel();
      _pingTimer = Timer.periodic(const Duration(seconds: 30), (_) {
        try {
          _wsChannel?.sink.add('ping');
        } catch (_) {}
      });

      if (kDebugMode) print('Connected to backend WebSocket: $wsUrl');
    } catch (e) {
      if (kDebugMode) print('Backend WS connect error: $e');
      _scheduleReconnect();
    }
  }

  void _scheduleReconnect() {
    if (_disposed) return;
    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(const Duration(seconds: 10), () {
      if (!_disposed) _connectToBackendWebSocket();
    });
  }

  void _handleWsMessage(dynamic rawMessage) {
    try {
      final msgStr = rawMessage as String;
      // Skip non-JSON messages like "pong"
      if (!msgStr.startsWith('{')) return;

      final data = jsonDecode(msgStr) as Map<String, dynamic>;
      final type = data['type'];

      if (type == 'state_change') {
        final symbol = data['symbol'] as String;
        final newState = _parseState(data['new_state']);
        final signalTime = data['signal_time'] != null
            ? DateTime.tryParse(data['signal_time'])
            : null;
        final qualityScore = data['quality_score'] != null
            ? (data['quality_score'] as num).toDouble()
            : null;

        // Update the matching coin in state
        final updatedCoins = state.coins.map((coin) {
          if (coin.symbol == symbol) {
            return coin.copyWith(
              state: newState,
              signalTime: signalTime,
              qualityScore: qualityScore,
            );
          }
          return coin;
        }).toList();

        state = state.copyWith(coins: updatedCoins);
      } else if (type == 'refresh') {
        // Server says full refresh needed
        refresh();
      }
    } catch (e) {
      if (kDebugMode) print('WS message parse error: $e');
    }
  }

  // ─── API operations ───

  Future<void> refresh() async {
    try {
      final data = await ApiService().getWatchlist();
      final coins = data.map((item) => _mapToCoin(item)).toList();
      state = WatchlistState(coins: coins, status: WatchlistStatus.loaded);

      // Cache the raw data
      _saveToCache(data.cast<Map<String, dynamic>>());
    } catch (e) {
      if (kDebugMode) print('Watchlist refresh error: $e');
      // If we have cached data, keep showing it
      if (state.coins.isNotEmpty) {
        state = state.copyWith(status: WatchlistStatus.loaded);
      } else {
        state = WatchlistState(
          status: WatchlistStatus.error,
          errorMessage: 'Failed to load watchlist. Check your connection.',
        );
      }
    }
  }

  WatchlistCoin _mapToCoin(dynamic item) {
    return WatchlistCoin(
      symbol: item['symbol'] ?? '',
      exchange: item['exchange'] ?? 'Binance',
      price: (item['price'] ?? 0).toDouble(),
      priceChangePct: (item['price_change_pct'] ?? 0).toDouble(),
      volume24h: (item['volume_24h'] ?? 0).toDouble(),
      quoteVolume24h: item['quote_volume_24h'] != null ? (item['quote_volume_24h']).toDouble() : null,
      high24h: (item['high_24h'] ?? 0).toDouble(),
      low24h: (item['low_24h'] ?? 0).toDouble(),
      trades24h: item['trades_24h'] != null ? (item['trades_24h'] as num).toInt() : null,
      state: _parseState(item['state']),
      signalTime: item['signal_time'] != null
          ? DateTime.tryParse(item['signal_time'].toString())
          : null,
      qualityScore: item['quality_score'] != null
          ? (item['quality_score'] as num).toDouble()
          : null,
      criteriaIds: (item['criteria_ids'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const ['gcdw_sar_cloud'],
      sparklineData:
          _generateSparkline((item['price_change_pct'] ?? 0).toDouble() >= 0),
    );
  }

  CoinSignalState _parseState(String? stateStr) {
    if (stateStr == null) return CoinSignalState.idle;
    switch (stateStr) {
      case 'SETUP_PHASE':
        return CoinSignalState.setupPhase;
      case 'WAITING_RED':
        return CoinSignalState.waitingRed;
      case 'RED_DETECTED':
        return CoinSignalState.redDetected;
      case 'WAITING_SAR':
        return CoinSignalState.waitingSar;
      case 'SIGNAL_ACTIVE':
        return CoinSignalState.signalActive;
      default:
        return CoinSignalState.idle;
    }
  }

  /// Add a coin to the watchlist via API.
  Future<void> addCoin(String symbol,
      {String exchange = 'Binance Spot', List<String>? criteriaIds, List<String>? invalidationIds}) async {
    final success = await ApiService().addCoin(symbol, exchange: exchange, criteriaIds: criteriaIds, invalidationIds: invalidationIds);
    if (success) {
      await refresh();
    }
  }

  /// Remove a coin from the watchlist via API.
  Future<void> removeCoin(String symbol) async {
    final success = await ApiService().removeCoin(symbol);
    if (success) {
      await refresh();
    }
  }

  Future<void> clearCoins() async {
    final success = await ApiService().clearWatchlist();
    if (success) {
      state = state.copyWith(coins: []);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('cached_watchlist', '[]');
    }
  }

  static List<double> _generateSparkline(bool bullish) {
    final rng = Random();
    final data = <double>[];
    double val = 50.0 + rng.nextDouble() * 50;
    for (int i = 0; i < 24; i++) {
      val += (rng.nextDouble() - (bullish ? 0.35 : 0.65)) * 8;
      data.add(val.clamp(10, 200));
    }
    return data;
  }

  @override
  void dispose() {
    _disposed = true;
    _wsSubscription?.cancel();
    _wsChannel?.sink.close();
    _reconnectTimer?.cancel();
    _pingTimer?.cancel();
    super.dispose();
  }
}

/// Global provider for the watchlist.
final watchlistProvider =
    StateNotifierProvider<WatchlistNotifier, WatchlistState>((ref) {
  return WatchlistNotifier();
});

/// Convenience provider: just the coins list.
final watchlistCoinsProvider = Provider<List<WatchlistCoin>>((ref) {
  return ref.watch(watchlistProvider).coins;
});

/// Provider that returns only coins with active signals (sorted by signal time).
final activeSignalsProvider = Provider<List<WatchlistCoin>>((ref) {
  final coins = ref.watch(watchlistCoinsProvider);
  final active = coins.where((c) => c.hasActiveSignal).toList();
  active.sort((a, b) {
    final aTime = a.signalTime ?? DateTime(2000);
    final bTime = b.signalTime ?? DateTime(2000);
    return bTime.compareTo(aTime);
  });
  return active;
});

/// Quality report provider that fetches from backend
final qualityReportProvider =
    FutureProvider.family<QualityReport?, String>((ref, symbol) async {
  final data = await ApiService().getQualityReport(symbol);
  if (data == null) return null;

  final checksData = data['checks'] as List? ?? [];
  final checks = checksData
      .map((c) => QualityCheck(
            name: c['name'],
            description: c['description'],
            passed: c['passed'] ?? false,
            detail: c['detail'],
            value: c['value'] != null ? (c['value'] as num).toDouble() : null,
            maxValue: c['max_value'] != null ? (c['max_value'] as num).toDouble() : null,
            unit: c['unit'],
          ))
      .toList();

  return QualityReport(
    coinSymbol: data['symbol'] ?? symbol,
    overallScore: (data['overall_score'] as num).toDouble(),
    evaluatedAt: DateTime.parse(data['evaluated_at']),
    checks: checks,
  );
});
