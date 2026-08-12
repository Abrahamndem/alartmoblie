import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:alarttrade/core/network/api_service.dart';
import 'package:alarttrade/core/models/chart_data.dart';

class OhlcParams {
  final String symbol;
  final String interval;
  final String exchange;

  OhlcParams(this.symbol, this.interval, this.exchange);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is OhlcParams &&
          runtimeType == other.runtimeType &&
          symbol == other.symbol &&
          interval == other.interval &&
          exchange == other.exchange;

  @override
  int get hashCode => symbol.hashCode ^ interval.hashCode ^ exchange.hashCode;
}

/// Returns a Stream<List<Ohlc>> for the given symbol and timeframe.
final ohlcProvider =
    StreamProvider.autoDispose.family<List<Ohlc>, OhlcParams>((ref, params) async* {
  final api = ApiService();
  while (true) {
    try {
      final res = await api.getCoinOhlc(params.symbol, interval: params.interval, exchange: params.exchange);
      if (res != null) {
        yield (res as List).map((e) => Ohlc.fromJson(e)).toList();
      }
    } catch (e) {
      print('Polling OHLC error: $e');
    }
    await Future.delayed(const Duration(minutes: 1));
  }
});
