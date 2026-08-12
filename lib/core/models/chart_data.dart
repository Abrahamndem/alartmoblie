class Ohlc {
  final int time;
  final double open;
  final double high;
  final double low;
  final double close;

  final double? ema_t;
  final double? ema_s;
  final double? ema_m;
  final double? ema_l;
  final double? sma_20;
  final double? bb_bbm;
  final double? bb_bbh;
  final double? bb_bbl;
  final double? psar;
  final double? psar_up;
  final double? psar_down;
  final double? ichi_conversion_line;
  final double? ichi_base_line;
  final double? ichi_leading_span_a;
  final double? ichi_leading_span_b;
  final double? ichi_lagging_span;
  final double? gcdw;
  final double? sma_25;

  Ohlc({
    required this.time,
    required this.open,
    required this.high,
    required this.low,
    required this.close,
    this.ema_t,
    this.ema_s,
    this.ema_m,
    this.ema_l,
    this.sma_20,
    this.bb_bbm,
    this.bb_bbh,
    this.bb_bbl,
    this.psar,
    this.psar_up,
    this.psar_down,
    this.ichi_conversion_line,
    this.ichi_base_line,
    this.ichi_leading_span_a,
    this.ichi_leading_span_b,
    this.ichi_lagging_span,
    this.gcdw,
    this.sma_25,
  });

  factory Ohlc.fromJson(Map<String, dynamic> json) => Ohlc(
        time: json['time'] as int,
        open: (json['open'] as num).toDouble(),
        high: (json['high'] as num).toDouble(),
        low: (json['low'] as num).toDouble(),
        close: (json['close'] as num).toDouble(),
        ema_t: json['ema_t'] != null ? (json['ema_t'] as num).toDouble() : null,
        ema_s: json['ema_s'] != null ? (json['ema_s'] as num).toDouble() : null,
        ema_m: json['ema_m'] != null ? (json['ema_m'] as num).toDouble() : null,
        ema_l: json['ema_l'] != null ? (json['ema_l'] as num).toDouble() : null,
        sma_20:
            json['sma_20'] != null ? (json['sma_20'] as num).toDouble() : null,
        bb_bbm:
            json['bb_bbm'] != null ? (json['bb_bbm'] as num).toDouble() : null,
        bb_bbh:
            json['bb_bbh'] != null ? (json['bb_bbh'] as num).toDouble() : null,
        bb_bbl:
            json['bb_bbl'] != null ? (json['bb_bbl'] as num).toDouble() : null,
        psar: json['psar'] != null ? (json['psar'] as num).toDouble() : null,
        psar_up: json['psar_up'] != null
            ? (json['psar_up'] as num).toDouble()
            : null,
        psar_down: json['psar_down'] != null
            ? (json['psar_down'] as num).toDouble()
            : null,
        ichi_conversion_line: json['ichi_conversion_line'] != null
            ? (json['ichi_conversion_line'] as num).toDouble()
            : null,
        ichi_base_line: json['ichi_base_line'] != null
            ? (json['ichi_base_line'] as num).toDouble()
            : null,
        ichi_leading_span_a: json['ichi_leading_span_a'] != null
            ? (json['ichi_leading_span_a'] as num).toDouble()
            : null,
        ichi_leading_span_b: json['ichi_leading_span_b'] != null
            ? (json['ichi_leading_span_b'] as num).toDouble()
            : null,
        ichi_lagging_span: json['ichi_lagging_span'] != null
            ? (json['ichi_lagging_span'] as num).toDouble()
            : null,
        gcdw: json['gcdw'] != null ? (json['gcdw'] as num).toDouble() : null,
        sma_25: json['sma_25'] != null ? (json['sma_25'] as num).toDouble() : null,
      );

  factory Ohlc.fromWebSocket(Map<String, dynamic> kline) => Ohlc(
        time: kline['t'] as int,
        open: (kline['o'] as num).toDouble(),
        high: (kline['h'] as num).toDouble(),
        low: (kline['l'] as num).toDouble(),
        close: (kline['c'] as num).toDouble(),
        // WebSocket data doesn't include indicator values, so they remain null
        ema_t: null,
        ema_s: null,
        ema_m: null,
        ema_l: null,
        sma_20: null,
        bb_bbm: null,
        bb_bbh: null,
        bb_bbl: null,
        psar: null,
        psar_up: null,
        psar_down: null,
        ichi_conversion_line: null,
        ichi_base_line: null,
        ichi_leading_span_a: null,
        ichi_leading_span_b: null,
        ichi_lagging_span: null,
        gcdw: null,
        sma_25: null,
      );
}
