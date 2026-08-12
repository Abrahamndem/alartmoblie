import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import '../models/chart_data.dart';

/// A professional-grade chart inspired by TradingView / Bybit / Binance.
/// Draws OHLC candlesticks plus any number of indicator overlays with
/// polished, platform-quality styling.
class IndicatorChart extends StatelessWidget {
  final List<Ohlc> ohlcData;
  final Set<String> enabledIndicators;
  final bool isDarkMode;

  const IndicatorChart({
    Key? key,
    required this.ohlcData,
    required this.enabledIndicators,
    required this.isDarkMode,
  }) : super(key: key);

  // ─── TradingView-inspired color palette ───────────────────────────
  // Candle colors
  static const _bullGreen = Color(0xFF26A69A); // TradingView green
  static const _bearRed = Color(0xFFEF5350); // TradingView red

  // EMA colors (TradingView defaults)
  static const _emaT = Color(0xFFFFD54F); // Gold / T-line
  static const _emaS = Color(0xFF42A5F5); // Blue / short
  static const _emaM = Color(0xFFFF7043); // Orange / medium
  static const _emaL = Color(0xFFAB47BC); // Purple / long

  // SMA / Bollinger
  static const _sma20 = Color(0xFF78909C); // Blue-grey
  static const _sma25 = Color(0xFFE91E63); // Pink for SMA 25
  static const _bbMiddle = Color(0xFF78909C);
  static const _bbBand = Color(0xFF546E7A);

  // GCDW Gaussian Channel
  static const _gcdw = Color(0xFF00E676); // Bright Green

  // Parabolic SAR
  static const _sarBullish =
      Color(0xFF2962FF); // Bright Blue (distinct from candles)
  static const _sarBearish = Color.fromARGB(255, 237, 17, 193);

  // Ichimoku palette (TradingView style)
  static const _ichiTenkan = Color(0xFF2196F3); // Blue
  static const _ichiKijun = Color(0xFFB71C1C); // Deep red
  static const _ichiSpanA = Color(0xFF26A69A); // Green
  static const _ichiSpanB = Color(0xFFEF5350); // Red
  static const _ichiChikou = Color(0xFF7E57C2); // Purple
  static const _cloudBullish = Color(0x1A26A69A); // Green cloud
  static const _cloudBearish = Color(0x1AEF5350); // Red cloud

  @override
  Widget build(BuildContext context) {
    if (ohlcData.isEmpty) {
      return Center(
        child: Text(
          'No data available',
          style: TextStyle(
            color: isDarkMode ? Colors.white38 : Colors.black38,
            fontSize: 13,
          ),
        ),
      );
    }

    final List<CartesianSeries<dynamic, DateTime>> series =
        <CartesianSeries<dynamic, DateTime>>[];

    // ─── 1. Candlestick series ──────────────────────────────────────
    series.add(
      CandleSeries<Ohlc, DateTime>(
        dataSource: ohlcData,
        xValueMapper: (Ohlc o, _) =>
            DateTime.fromMillisecondsSinceEpoch(o.time),
        lowValueMapper: (Ohlc o, _) => o.low,
        highValueMapper: (Ohlc o, _) => o.high,
        openValueMapper: (Ohlc o, _) => o.open,
        closeValueMapper: (Ohlc o, _) => o.close,
        bullColor: _bullGreen,
        bearColor: _bearRed,
        enableSolidCandles: true,
        name: 'Price',
        enableTooltip: true,
        animationDuration: 0,
      ),
    );

    // ─── 2. EMA overlays ────────────────────────────────────────────
    _addSmooth('t_line_ema', 'EMA (T)', (o) => o.ema_t, _emaT, 1.2, series);
    _addSmooth('short_ema', 'EMA (S)', (o) => o.ema_s, _emaS, 1.2, series);
    _addSmooth('medium_ema', 'EMA (M)', (o) => o.ema_m, _emaM, 1.2, series);
    _addSmooth('long_ema', 'EMA (L)', (o) => o.ema_l, _emaL, 1.2, series);

    // ─── 3. SMA 20 & 25 ────────────────────────────────────────────
    if (enabledIndicators.contains('sma_20')) {
      _addSmooth('sma_20', 'SMA 20', (o) => o.sma_20, _sma20, 1.0, series);
    }
    if (enabledIndicators.contains('sma_25')) {
      _addSmooth('sma_25', 'SMA 25', (o) => o.sma_25, _sma25, 1.5, series);
    }

    // ─── GCDW Gaussian Channel ──────────────────────────────────────
    if (enabledIndicators.contains('gcdw')) {
      series.add(
        ScatterSeries<Ohlc, DateTime>(
          dataSource: ohlcData,
          xValueMapper: (Ohlc o, _) => DateTime.fromMillisecondsSinceEpoch(o.time),
          yValueMapper: (Ohlc o, _) => o.gcdw ?? double.nan,
          pointColorMapper: (Ohlc o, int index) {
            if (index == 0 || o.gcdw == null) return _gcdw;
            final prev = ohlcData[index - 1];
            if (prev.gcdw == null) return _gcdw;
            return o.gcdw! > prev.gcdw! ? _gcdw : _bearRed; // Green if rising, Red if falling
          },
          markerSettings: const MarkerSettings(
            isVisible: true,
            height: 10,
            width: 10,
            shape: DataMarkerType.diamond,
          ),
          name: 'GCDW',
          animationDuration: 0,
          enableTooltip: false,
        ),
      );
    }

    // ─── 4. Bollinger Bands ─────────────────────────────────────────
    if (enabledIndicators.contains('bollinger')) {
      // Fill between upper and lower band
      series.add(
        RangeAreaSeries<Ohlc, DateTime>(
          dataSource: ohlcData,
          xValueMapper: (Ohlc o, _) =>
              DateTime.fromMillisecondsSinceEpoch(o.time),
          highValueMapper: (Ohlc o, _) => o.bb_bbh ?? double.nan,
          lowValueMapper: (Ohlc o, _) => o.bb_bbl ?? double.nan,
          name: 'BB Fill',
          color: isDarkMode ? const Color(0x0D78909C) : const Color(0x1478909C),
          borderColor: Colors.transparent,
          animationDuration: 0,
        ),
      );
      // Middle band (SMA)
      _addSmooth('bb_bbm', 'BB Mid', (o) => o.bb_bbm, _bbMiddle, 1.0, series);
      // Upper band
      _addDashed('bb_bbh', 'BB Upper', (o) => o.bb_bbh, _bbBand, 1.0, series);
      // Lower band
      _addDashed('bb_bbl', 'BB Lower', (o) => o.bb_bbl, _bbBand, 1.0, series);
    }

    // ─── 5. Parabolic SAR ───────────────────────────────────────────
    if (enabledIndicators.contains('parabolic_sar')) {
      // Split into bullish (below price) and bearish (above price) dots
      // for proper coloring like TradingView
      series.add(
        ScatterSeries<Ohlc, DateTime>(
          dataSource: ohlcData.where((o) => o.psar != null).toList(),
          xValueMapper: (Ohlc o, _) =>
              DateTime.fromMillisecondsSinceEpoch(o.time),
          yValueMapper: (Ohlc o, _) => o.psar,
          pointColorMapper: (Ohlc o, _) {
            // Bullish SAR = dots below candle, Bearish = above
            if (o.psar != null && o.psar! < o.close) {
              return _sarBullish;
            }
            return _sarBearish;
          },
          name: 'SAR',
          markerSettings: const MarkerSettings(
            isVisible: true,
            color: Color.fromARGB(155, 255, 169, 39),
            height: 2,
            width: 2,
            shape: DataMarkerType.circle,
            borderWidth: 0,
          ),
          animationDuration: 0,
          enableTooltip: false, // Trackball handles the tooltip now
        ),
      );
    }

    // ─── 6. Ichimoku Cloud ──────────────────────────────────────────
    if (enabledIndicators.contains('ichimoku')) {
      // Cloud fill (bullish = green tint, bearish = red tint)
      // We use two range-area series to color the cloud properly
      final bullishCloud = <Ohlc>[];
      final bearishCloud = <Ohlc>[];
      for (final o in ohlcData) {
        if (o.ichi_leading_span_a != null && o.ichi_leading_span_b != null) {
          if (o.ichi_leading_span_a! >= o.ichi_leading_span_b!) {
            bullishCloud.add(o);
          } else {
            bearishCloud.add(o);
          }
        }
      }

      if (bullishCloud.isNotEmpty) {
        series.add(
          RangeAreaSeries<Ohlc, DateTime>(
            dataSource: bullishCloud,
            xValueMapper: (Ohlc o, _) =>
                DateTime.fromMillisecondsSinceEpoch(o.time),
            highValueMapper: (Ohlc o, _) => o.ichi_leading_span_a,
            lowValueMapper: (Ohlc o, _) => o.ichi_leading_span_b,
            name: 'Cloud (Bull)',
            color: _cloudBullish,
            borderColor: Colors.transparent,
            animationDuration: 0,
          ),
        );
      }

      if (bearishCloud.isNotEmpty) {
        series.add(
          RangeAreaSeries<Ohlc, DateTime>(
            dataSource: bearishCloud,
            xValueMapper: (Ohlc o, _) =>
                DateTime.fromMillisecondsSinceEpoch(o.time),
            highValueMapper: (Ohlc o, _) => o.ichi_leading_span_b,
            lowValueMapper: (Ohlc o, _) => o.ichi_leading_span_a,
            name: 'Cloud (Bear)',
            color: _cloudBearish,
            borderColor: Colors.transparent,
            animationDuration: 0,
          ),
        );
      }

      // Senkou Span A (cloud boundary)
      _addSmooth('ichi_leading_span_a', 'Span A', (o) => o.ichi_leading_span_a,
          _ichiSpanA, 1.0, series);
      // Senkou Span B (cloud boundary)
      _addSmooth('ichi_leading_span_b', 'Span B', (o) => o.ichi_leading_span_b,
          _ichiSpanB, 1.0, series);
      // Conversion line (Tenkan-sen)
      _addSmooth('ichi_conversion_line', 'Tenkan',
          (o) => o.ichi_conversion_line, _ichiTenkan, 1.5, series);
      // Base line (Kijun-sen)
      _addSmooth('ichi_base_line', 'Kijun', (o) => o.ichi_base_line, _ichiKijun,
          1.5, series);
      // Lagging span (Chikou)
      _addDashed('ichi_lagging_span', 'Chikou', (o) => o.ichi_lagging_span,
          _ichiChikou, 1.2, series);
    }

    // ─── Chart background ───────────────────────────────────────────
    final bgColor = isDarkMode
        ? const Color(0xFF131722) // TradingView dark bg
        : const Color(0xFFFFFFFF);

    // ─── Build the chart ────────────────────────────────────────────
    return SfCartesianChart(
      margin: const EdgeInsets.only(left: 4, right: 4, top: 8, bottom: 0),
      plotAreaBorderWidth: 0,
      backgroundColor: bgColor,
      plotAreaBackgroundColor: bgColor,

      // X axis — minimal, professional
      primaryXAxis: DateTimeCategoryAxis(
        intervalType: DateTimeIntervalType.auto,
        edgeLabelPlacement: EdgeLabelPlacement.shift,
        majorGridLines: MajorGridLines(
          width: 0.3,
          color: isDarkMode ? const Color(0xFF2A2E39) : const Color(0xFFE0E3EB),
        ),
        axisLine: const AxisLine(width: 0),
        labelStyle: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w400,
          color: isDarkMode ? const Color(0xFF787B86) : const Color(0xFF787B86),
        ),
        majorTickLines: const MajorTickLines(width: 0),
      ),

      // Y axis — right-aligned (standard for crypto charts)
      primaryYAxis: NumericAxis(
        opposedPosition: true,
        labelFormat: '{value}',
        numberFormat: null,
        majorGridLines: MajorGridLines(
          width: 0.3,
          color: isDarkMode ? const Color(0xFF2A2E39) : const Color(0xFFE0E3EB),
          dashArray: const <double>[4, 3],
        ),
        axisLine: const AxisLine(width: 0),
        labelStyle: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w500,
          color: isDarkMode ? const Color(0xFF787B86) : const Color(0xFF787B86),
        ),
        majorTickLines: const MajorTickLines(width: 0),
      ),

      series: series,

      // Professional tooltip (lightweight)
      tooltipBehavior: TooltipBehavior(
        enable: false,
      ),

      // Trackball for OHLC data inspection (replaces crosshair)
      trackballBehavior: TrackballBehavior(
        enable: true,
        activationMode: ActivationMode.singleTap,
        tooltipDisplayMode: TrackballDisplayMode.groupAllPoints,
        lineType: TrackballLineType.vertical,
        lineColor:
            isDarkMode ? const Color(0xFF363A45) : const Color(0xFFB2B5BE),
        lineWidth: 0.8,
        lineDashArray: const <double>[4, 3],
        tooltipSettings: InteractiveTooltip(
          enable: true,
          color: isDarkMode ? const Color(0xFF1E222D) : Colors.white,
          textStyle: TextStyle(
            color:
                isDarkMode ? const Color(0xFFD1D4DC) : const Color(0xFF131722),
            fontSize: 10,
            fontWeight: FontWeight.w500,
          ),
          borderColor:
              isDarkMode ? const Color(0xFF363A45) : const Color(0xFFE0E3EB),
          borderWidth: 1,
        ),
        markerSettings: const TrackballMarkerSettings(
          markerVisibility: TrackballVisibilityMode.visible,
          height: 5,
          width: 5,
          borderWidth: 1,
        ),
      ),

      // Zoom/pan — lighter config
      zoomPanBehavior: ZoomPanBehavior(
        enablePinching: true,
        enablePanning: true,
        enableDoubleTapZooming: true,
        zoomMode: ZoomMode.x,
      ),
    );
  }

  // ─── Helper: solid indicator line ─────────────────────────────────
  void _addSmooth(
    String key,
    String name,
    double? Function(Ohlc) valueMapper,
    Color color,
    double width,
    List<CartesianSeries<dynamic, DateTime>> series,
  ) {
    if (!enabledIndicators.contains(key) &&
        !enabledIndicators.contains(_parentKey(key))) return;
    series.add(
      FastLineSeries<Ohlc, DateTime>(
        dataSource: ohlcData,
        xValueMapper: (Ohlc o, _) =>
            DateTime.fromMillisecondsSinceEpoch(o.time),
        yValueMapper: (Ohlc o, _) => valueMapper(o) ?? double.nan,
        name: name,
        color: color,
        width: width,
        animationDuration: 0,
        enableTooltip: false,
      ),
    );
  }

  // ─── Helper: dashed indicator line ────────────────────────────────
  void _addDashed(
    String key,
    String name,
    double? Function(Ohlc) valueMapper,
    Color color,
    double width,
    List<CartesianSeries<dynamic, DateTime>> series,
  ) {
    if (!enabledIndicators.contains(key) &&
        !enabledIndicators.contains(_parentKey(key))) return;
    series.add(
      FastLineSeries<Ohlc, DateTime>(
        dataSource: ohlcData,
        xValueMapper: (Ohlc o, _) =>
            DateTime.fromMillisecondsSinceEpoch(o.time),
        yValueMapper: (Ohlc o, _) => valueMapper(o) ?? double.nan,
        name: name,
        color: color,
        width: width,
        dashArray: const <double>[5, 3],
        animationDuration: 0,
        enableTooltip: false,
      ),
    );
  }

  /// Maps sub-keys like 'bb_bbm' to parent toggle key 'bollinger'
  /// and 'ichi_*' to 'ichimoku' so that toggling the parent enables all sub-indicators.
  String _parentKey(String key) {
    if (key.startsWith('bb_')) return 'bollinger';
    if (key.startsWith('ichi_')) return 'ichimoku';
    return key;
  }
}
