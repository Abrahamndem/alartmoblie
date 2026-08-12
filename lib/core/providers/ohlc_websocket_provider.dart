import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:alarttrade/core/models/chart_data.dart';
import 'package:alarttrade/core/network/websocket_service.dart';
import 'package:alarttrade/core/constants/app_constants.dart';

/// State notifier that manages OHLC data for a symbol using WebSocket updates
class OhicWebsocketNotifier extends StateNotifier<List<Ohlc>> {
  OhicWebsocketNotifier(this._symbol) : super([]) {
    _initialize();
  }

  final String _symbol;
  final WebSocketService _wsService = WebSocketService();

  void _initialize() async {
    // Subscribe to WebSocket updates for this symbol
    _wsService.connectToKlineStream(
      _symbol,
      '4h', // Using 4h timeframe as per the app configuration
      (Ohlc kline) {
        // When we receive new kline data, update our state
        _updateOhlcData(kline);
      },
    );
  }

  void _updateOhlcData(Ohlc newCandle) {
    // If we have no data, just add the candle
    if (state.isEmpty) {
      state = [newCandle];
      return;
    }

    // Check if the new candle has the same timestamp as the last one
    // If so, it's an update to the same candle (not yet closed)
    final lastCandle = state.last;
    if (lastCandle.time == newCandle.time) {
      // Update the last candle with new data (but don't change the time)
      final updatedCandle = Ohlc(
        time: lastCandle.time,
        open: newCandle.open, // Use the new open price
        high: newCandle.high,
        low: newCandle.low,
        close: newCandle.close,
        // For indicator values, we'll keep the existing ones for now
        // These would need to be calculated server-side or we'd need to maintain
        // our own technical indicator calculations
        ema_t: lastCandle.ema_t,
        ema_s: lastCandle.ema_s,
        ema_m: lastCandle.ema_m,
        ema_l: lastCandle.ema_l,
        sma_20: lastCandle.sma_20,
        bb_bbm: lastCandle.bb_bbm,
        bb_bbh: lastCandle.bb_bbh,
        bb_bbl: lastCandle.bb_bbl,
        psar: lastCandle.psar,
        psar_up: lastCandle.psar_up,
        psar_down: lastCandle.psar_down,
        ichi_conversion_line: lastCandle.ichi_conversion_line,
        ichi_base_line: lastCandle.ichi_base_line,
        ichi_leading_span_a: lastCandle.ichi_leading_span_a,
        ichi_leading_span_b: lastCandle.ichi_leading_span_b,
        ichi_lagging_span: lastCandle.ichi_lagging_span,
      );

      // Replace the last candle in the list
      final updatedList = List<Ohlc>.from(state);
      updatedList[updatedList.length - 1] = updatedCandle;
      state = updatedList;
    } else {
      // New candle with different time - append it
      state = [
        ...state,
        newCandle,
      ];
    }
  }

  @override
  void dispose() {
    _wsService.disconnectFromStream(_symbol);
    super.dispose();
  }
}

/// Provider that returns OHLC data for a specific symbol via WebSocket
final ohlcWebsocketProvider =
    StateNotifierProviderFamily<OhicWebsocketNotifier, List<Ohlc>, String>(
        (ref, symbol) {
  return OhicWebsocketNotifier(symbol);
});
