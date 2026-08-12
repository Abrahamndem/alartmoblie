import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/coin_logo.dart';
import '../../../core/network/api_service.dart';
import '../../watchlist/providers/watchlist_provider.dart';
import '../../watchlist/models/watchlist_coin.dart';
import '../../watchlist/models/quality_report.dart';
import '../../../core/widgets/indicator_chart.dart';
import '../providers/ohlc_provider.dart';
import '../../../core/providers/settings_provider.dart';
import '../../settings/presentation/settings_screen.dart'; // Add this for SettingsScreen navigation

class CoinDetailsScreen extends ConsumerStatefulWidget {
  final String symbol;
  const CoinDetailsScreen({super.key, required this.symbol});

  @override
  ConsumerState<CoinDetailsScreen> createState() => _CoinDetailsScreenState();
}

class _CoinDetailsScreenState extends ConsumerState<CoinDetailsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  Map<String, dynamic>? _marketData;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _loadMarketData();
  }

  Future<void> _loadMarketData() async {
    try {
      final data = await ApiService().getCoinMarketData(widget.symbol);
      if (mounted && data != null) {
        setState(() => _marketData = data);
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final coins = ref.watch(watchlistCoinsProvider);
    final coin = coins.firstWhere((c) => c.symbol == widget.symbol,
        orElse: () => WatchlistCoin(symbol: widget.symbol, exchange: 'Binance Spot'));
    final qualityReport = ref.watch(qualityReportProvider(widget.symbol)).valueOrNull;
    
    // Provide a default empty quality report if none exists
    final reportToUse = qualityReport ?? QualityReport(
      coinSymbol: coin.symbol,
      overallScore: 0,
      checks: [
        QualityCheck(name: 'Trend Alignment', description: 'Trend status', passed: false, detail: 'Waiting for signal confirmation'),
        QualityCheck(name: 'Volume Confirmation', description: 'Volume profile', passed: false, detail: 'Analyzing volume profile'),
        QualityCheck(name: 'Support/Resistance', description: 'Key levels', passed: false, detail: 'Calculating key levels'),
        QualityCheck(name: 'Volatility Expansion', description: 'Price action', passed: false, detail: 'Monitoring price action'),
      ],
      evaluatedAt: DateTime.now(),
    );

    final changeColor = coin.isPositiveChange ? AppColors.green : AppColors.red;
    final baseAsset = coin.symbol.replaceAll('USDT', '').replaceAll('PERP', '');

    return Scaffold(
      backgroundColor: context.bg,
      body: SafeArea(
        child: Column(
          children: [
            // ─── Top Bar ───
            _buildTopBar(context, coin, changeColor),
            // ─── Tabs: Chart / Overview / Data / Feed ───
            _buildTabBar(context),
            // ─── Price + 24h stats row (Always visible) ───
            _buildPriceRow(context, coin, changeColor, _marketData),
            // ─── Tab Content ───
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  // 1. Chart Tab
                  Column(
                    children: [
                      _buildTimeframeBar(context),
                      Expanded(child: _buildChart(context, ref, coin)),
                      _buildSetupPanel(context, coin, reportToUse),
                      const SizedBox(height: 80), // Prevent bottom nav bar from hiding the panel
                    ],
                  ),
                  // 2. Overview Tab
                  SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    child: Column(
                      children: [
                        _buildQualityCard(context, coin, reportToUse),
                        const SizedBox(height: 16),
                        _buildInvalidationCard(context),
                        const SizedBox(height: 80), // Prevent bottom nav bar from hiding content
                      ],
                    ),
                  ),
                  // 3. Data Tab
                  Center(
                      child: Text('Market Data Placeholder',
                          style: TextStyle(color: context.text3))),
                  // 4. Feed Tab
                  Center(
                      child: Text('News Feed Placeholder',
                          style: TextStyle(color: context.text3))),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context, WatchlistCoin coin, Color changeColor) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => context.pop(),
            child: Padding(
              padding: const EdgeInsets.all(6),
              child: Icon(Icons.arrow_back_ios_new, size: 18, color: context.text),
            ),
          ),
          const SizedBox(width: 4),
          CoinLogo(symbol: coin.symbol, size: 24),
          const SizedBox(width: 6),
          Text(coin.symbol,
              style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: context.text)),
          const SizedBox(width: 6),
          Text('Perp',
              style: TextStyle(
                  fontSize: 11,
                  color: context.text3,
                  fontWeight: FontWeight.w600)),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
            decoration: BoxDecoration(
              color: changeColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(coin.formattedChange,
                style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: changeColor)),
          ),
          const Spacer(),
          IconButton(
              icon: Icon(Icons.candlestick_chart_outlined,
                  size: 20, color: context.text2),
              onPressed: () {}),
          IconButton(
              icon: Icon(Icons.star_border, size: 20, color: context.text2),
              onPressed: () {}),
          IconButton(
              icon: Icon(Icons.notifications_none,
                  size: 20, color: context.text2),
              onPressed: () {}),
        ],
      ),
    );
  }

  Widget _buildTabBar(BuildContext context) {
    return TabBar(
      controller: _tabController,
      isScrollable: true,
      tabAlignment: TabAlignment.start,
      indicatorColor: AppColors.yellow,
      indicatorWeight: 2,
      labelColor: context.text,
      unselectedLabelColor: context.text3,
      labelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
      unselectedLabelStyle:
          const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
      dividerColor: Colors.transparent,
      tabs: const [
        Tab(text: 'Chart'),
        Tab(text: 'Overview'),
        Tab(text: 'Data'),
        Tab(text: 'Feed'),
      ],
    );
  }

  Widget _buildPriceRow(
      BuildContext context, WatchlistCoin coin, Color changeColor, Map<String, dynamic>? marketData) {
    // Format helper for nullable market data values
    String _fmt(dynamic val, {bool dollar = true}) {
      if (val == null) return '--';
      final num n = val is num ? val : 0;
      if (n == 0) return '--';
      final formatted = WatchlistCoin.formatLargeNumber(n.toDouble());
      return dollar ? '\$$formatted' : formatted;
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('Market Data',
                  style: TextStyle(fontSize: 12, color: context.text3, fontWeight: FontWeight.w500)),
              const SizedBox(width: 4),
              Icon(Icons.arrow_drop_down, size: 16, color: context.text3),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Left: Price + change + High/Low
              Expanded(
                flex: 5,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(coin.formattedPrice,
                        style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.5,
                            color: context.text)),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: changeColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(coin.formattedChange,
                          style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: changeColor)),
                    ),
                    const SizedBox(height: 16),
                    Padding(
                      padding: const EdgeInsets.only(right: 24),
                      child: _buildGridStatRow(
                          context,
                          '24h High',
                          coin.high24h != null
                              ? '\$${WatchlistCoin.formatLargeNumber(coin.high24h!)}'
                              : '--'),
                    ),
                    const SizedBox(height: 4),
                    Padding(
                      padding: const EdgeInsets.only(right: 24),
                      child: _buildGridStatRow(
                          context,
                          '24h Low',
                          coin.low24h != null
                              ? '\$${WatchlistCoin.formatLargeNumber(coin.low24h!)}'
                              : '--'),
                    ),
                  ],
                ),
              ),
              // Right: The 6-row grid — all real data
              Expanded(
                flex: 4,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    _buildGridStatRow(context, 'Mkt Cap',
                        _fmt(marketData?['market_cap']), isRight: true),
                    const SizedBox(height: 6),
                    _buildGridStatRow(context, 'Chain.Lq',
                        _fmt(marketData?['chain_liquidity']), isRight: true),
                    const SizedBox(height: 6),
                    _buildGridStatRow(context, 'Chain.Holders',
                        _fmt(marketData?['chain_holders'], dollar: false), isRight: true),
                    const SizedBox(height: 6),
                    _buildGridStatRow(context, 'FDV',
                        _fmt(marketData?['fdv']), isRight: true),
                    const SizedBox(height: 6),
                    _buildGridStatRow(
                        context,
                        '24h Vol',
                        _fmt(marketData?['volume_24h'] ?? coin.quoteVolume24h),
                        isRight: true),
                    const SizedBox(height: 6),
                    _buildGridStatRow(
                        context,
                        '24h Txs',
                        _fmt(marketData?['trades_24h'] ?? coin.trades24h?.toDouble(), dollar: false),
                        isRight: true),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGridStatRow(BuildContext context, String label, String value, {bool isRight = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: TextStyle(
                fontSize: 11,
                color: context.text3,
                fontWeight: FontWeight.w500,
                decoration: TextDecoration.underline,
                decorationStyle: TextDecorationStyle.dotted,
                decorationColor: context.text3.withValues(alpha: 0.5))),
        if (isRight) const SizedBox(width: 12),
        Text(value,
            style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: context.text)),
      ],
    );
  }

  Widget _buildStatRow(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('$label  ',
              style: TextStyle(fontSize: 10, color: context.text3)),
          Text(value,
              style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: context.text)),
        ],
      ),
    );
  }

  String _selectedTimeframe = '4h'; // Default timeframe

  Widget _buildTimeframeBar(BuildContext context) {
    final tfs = ['Time', '15m', '1h', '4h', '1D', 'More▾'];
    return Container(
      height: 32,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          ...tfs.map((tf) {
            final isActive = tf == _selectedTimeframe;
            return GestureDetector(
              onTap: () {
                if (tf != 'More▾' && tf != 'Time') {
                  setState(() => _selectedTimeframe = tf);
                  // Future: Hook this up to ohlcProvider to fetch new data
                }
              },
              child: Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Text(tf,
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: isActive ? FontWeight.w800 : FontWeight.w500,
                        color: isActive ? context.text : context.text3)),
              ),
            );
          }),
          const Spacer(),
          Icon(Icons.edit_outlined, size: 16, color: context.text3),
          const SizedBox(width: 14),
          GestureDetector(
            onTap: () => _showChartSettingsModal(context, ref),
            child: Icon(Icons.settings_outlined, size: 16, color: context.text3),
          ),
          const SizedBox(width: 14),
          Icon(Icons.fullscreen, size: 18, color: context.text3),
        ],
      ),
    );
  }

  void _showChartSettingsModal(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      backgroundColor: context.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (BuildContext ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Text('Chart Settings',
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: context.text)),
                ),
                const SizedBox(height: 12),
                Divider(color: context.border, height: 1),
                const SizedBox(height: 8),
                Consumer(builder: (ctx, watchRef, _) {
                  final enabled = watchRef.watch(settingsProvider);
                  return Column(
                    children: [
                      _buildChartSettingTile(watchRef, 'gcdw', 'GCDW Channel', enabled),
                      _buildChartSettingTile(watchRef, 'sma_25', 'SMA 25', enabled),
                      _buildChartSettingTile(watchRef, 'ichimoku', 'Ichimoku Cloud', enabled),
                      _buildChartSettingTile(watchRef, 'parabolic_sar', 'Parabolic SAR', enabled),
                      _buildChartSettingTile(watchRef, 't_line_ema', 'T-Line EMA', enabled),
                      _buildChartSettingTile(watchRef, 'short_ema', 'Short EMA', enabled),
                      _buildChartSettingTile(watchRef, 'medium_ema', 'Medium EMA', enabled),
                      _buildChartSettingTile(watchRef, 'long_ema', 'Long EMA', enabled),
                      _buildChartSettingTile(watchRef, 'sma_20', 'SMA 20', enabled),
                      _buildChartSettingTile(watchRef, 'bollinger', 'Bollinger Bands', enabled),
                    ],
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildChartSettingTile(WidgetRef ref, String key, String title, Set<String> enabled) {
    final isOn = enabled.contains(key);
    return ListTile(
      title: Text(title,
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: ref.context.text)),
      trailing: Switch(
        value: isOn,
        onChanged: (_) => ref.read(settingsProvider.notifier).toggle(key),
        activeColor: AppColors.yellow,
        activeTrackColor: AppColors.yellow.withValues(alpha: 0.3),
      ),
    );
  }

  Widget _buildChart(BuildContext context, WidgetRef ref, WatchlistCoin coin) {
    return ref.watch(ohlcProvider(OhlcParams(widget.symbol, _selectedTimeframe, coin.exchange))).when(
          data: (ohlcList) {
            final isDark = context.isDarkMode;
            final enabledIndicators = ref.watch(settingsProvider);
            return IndicatorChart(
              ohlcData: ohlcList,
              enabledIndicators: enabledIndicators,
              isDarkMode: isDark,
            );
          },
          loading: () => Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: AppColors.yellow,
                  ),
                ),
                const SizedBox(height: 12),
                Text('Loading chart data…',
                    style: TextStyle(
                        fontSize: 12,
                        color: context.text3,
                        fontWeight: FontWeight.w500)),
              ],
            ),
          ),
          error: (e, _) => Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.signal_wifi_off, color: context.text3, size: 32),
                const SizedBox(height: 8),
                Text('Failed to load chart',
                    style: TextStyle(color: context.text3, fontSize: 13)),
                const SizedBox(height: 4),
                TextButton(
                  onPressed: () => ref.invalidate(ohlcProvider(OhlcParams(widget.symbol, _selectedTimeframe, coin.exchange))),
                  child: const Text('Retry',
                      style: TextStyle(color: AppColors.yellow)),
                ),
              ],
            ),
          ),
        );
  }

  Widget _buildSetupPanel(
      BuildContext context, WatchlistCoin coin, dynamic qualityReport) {
    final state = coin.state;
    final hasSignal = state == CoinSignalState.signalActive;
    final isCriteria2Only = coin.criteriaIds.length == 1 && coin.criteriaIds.contains('gcdw_bearish_trigger');

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
      decoration: BoxDecoration(
        color: context.surface,
        border: Border(top: BorderSide(color: context.border)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isCriteria2Only 
                ? '4H Bearish Setup (GCDW + SAR + 25 SMA)' 
                : '4H Bearish Setup (GCDW + SAR + Cloud)',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: context.text3,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              if (!isCriteria2Only) ...[
                _buildStepDot(context, 'RED',
                    state != CoinSignalState.idle &&
                        state != CoinSignalState.waitingRed,
                    state == CoinSignalState.waitingRed),
                _buildStepConnector(
                    context,
                    state != CoinSignalState.idle &&
                        state != CoinSignalState.waitingRed),
              ],
              _buildStepDot(
                  context,
                  isCriteria2Only ? 'GCDW Green' : 'GREEN',
                  state == CoinSignalState.setupPhase ||
                      state == CoinSignalState.signalActive,
                  isCriteria2Only ? state == CoinSignalState.idle : state == CoinSignalState.redDetected),
              _buildStepConnector(
                  context,
                  state == CoinSignalState.setupPhase ||
                      state == CoinSignalState.signalActive),
              _buildStepDot(context, isCriteria2Only ? 'SAR∩25 SMA' : 'SAR∩Cloud',
                  state == CoinSignalState.signalActive,
                  state == CoinSignalState.setupPhase),
              const SizedBox(width: 12),
              if (qualityReport != null)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _scoreColor(qualityReport.overallScore)
                        .withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.analytics_outlined,
                          size: 12,
                          color: _scoreColor(qualityReport.overallScore)),
                      const SizedBox(width: 4),
                      Text(
                          'Q: ${qualityReport.overallScore.toStringAsFixed(0)}',
                          style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: _scoreColor(
                                  qualityReport.overallScore))),
                    ],
                  ),
                ),
            ],
          ),
          if (hasSignal) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [
                  AppColors.yellow.withValues(alpha: 0.15),
                  AppColors.yellow.withValues(alpha: 0.05),
                ]),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                    color: AppColors.yellow.withValues(alpha: 0.3)),
              ),
              child: const Center(
                child: Text('⚡ SIGNAL ACTIVE — All Criteria Met',
                    style: TextStyle(
                        color: AppColors.yellow,
                        fontWeight: FontWeight.w700,
                        fontSize: 13)),
              ),
            ),
          ]
        ],
      ),
    );
  }

  Widget _buildStepDot(
      BuildContext context, String label, bool done, bool current) {
    final color = done
        ? AppColors.green
        : current
            ? AppColors.yellow
            : context.text3.withValues(alpha: 0.3);
    return Column(
      children: [
        Container(
          width: 18,
          height: 18,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: done ? color : Colors.transparent,
            border: Border.all(color: color, width: 2),
          ),
          child: done
              ? const Center(
                  child: Icon(Icons.check, size: 10, color: Colors.white))
              : null,
        ),
        const SizedBox(height: 2),
        Text(label,
            style: TextStyle(
                fontSize: 8,
                fontWeight: FontWeight.w700,
                color: done
                    ? AppColors.green
                    : current
                        ? AppColors.yellow
                        : context.text3)),
      ],
    );
  }

  Widget _buildStepConnector(BuildContext context, bool active) {
    return Expanded(
      child: Container(
        height: 2,
        margin: const EdgeInsets.only(bottom: 14),
        color: active ? AppColors.green : context.border,
      ),
    );
  }

  Widget _buildEmptyQuality(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: context.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: context.border)),
      child: Center(
        child: Text('Quality analysis will appear once setup begins.',
            style: TextStyle(color: context.text3, fontSize: 13)),
      ),
    );
  }

  Widget _buildQualityCard(
      BuildContext context, WatchlistCoin coin, dynamic report) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: context.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: context.border)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.analytics_outlined, size: 16, color: AppColors.yellow),
              const SizedBox(width: 6),
              Text('QUALITY ANALYSIS',
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: context.text2,
                      letterSpacing: 0.3)),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _buildScoreRing(context, report.overallScore),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${report.tier} quality setup',
                          style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: context.text)),
                      const SizedBox(height: 3),
                      Text(
                          'Score is informational only and never gates the signal.',
                          style: TextStyle(
                              fontSize: 12, color: context.text2, height: 1.4)),
                      const SizedBox(height: 6),
                      Text(
                          '${report.passedCount}/${report.checks.length} checks passed',
                          style: TextStyle(fontSize: 11, color: context.text3)),
                    ]),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ...report.checks.map<Widget>(
              (c) => _buildCheckRow(context, c)),
        ],
      ),
    );
  }

  Widget _buildScoreRing(BuildContext context, double score) {
    Color color = _scoreColor(score);
    return SizedBox(
      width: 68,
      height: 68,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CircularProgressIndicator(
              value: 1.0, strokeWidth: 6, color: color.withValues(alpha: 0.15)),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: score / 100),
            duration: const Duration(milliseconds: 800),
            curve: Curves.easeOutCubic,
            builder: (_, v, __) => CircularProgressIndicator(
                value: v,
                strokeWidth: 6,
                color: color,
                strokeCap: StrokeCap.round),
          ),
          Text(score.toStringAsFixed(0),
              style: TextStyle(
                  fontSize: 18, fontWeight: FontWeight.w800, color: color)),
        ],
      ),
    );
  }

  Widget _buildCheckRow(BuildContext context, QualityCheck check) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: check.passed ? context.greenDim : context.redDim),
                child: Center(
                    child: Icon(check.passed ? Icons.check : Icons.close,
                        size: 11,
                        color: check.passed ? AppColors.green : AppColors.red)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(check.name,
                        style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: context.text)),
                    if (check.detail != null && check.detail!.isNotEmpty)
                      Text(check.detail!,
                          style:
                              TextStyle(fontSize: 10.5, color: context.text3)),
                  ],
                ),
              ),
              if (check.value != null && check.unit != null)
                Text(
                  '${_formatCheckValue(check.value!, check.unit!)} ${check.unit}',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: check.passed ? AppColors.green : context.text,
                  ),
                ),
            ],
          ),
          if (check.value != null && check.maxValue != null) ...[
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.only(left: 30),
              child: Stack(
                children: [
                  Container(
                    height: 4,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: context.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  FractionallySizedBox(
                    widthFactor: (check.value!.abs() / check.maxValue!).clamp(0.0, 1.0),
                    child: Container(
                      height: 4,
                      decoration: BoxDecoration(
                        color: check.passed ? AppColors.green : AppColors.red,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInvalidationCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: context.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: context.border)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.shield_outlined, size: 16, color: AppColors.red),
              const SizedBox(width: 6),
              Text('INVALIDATION CONDITIONS',
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: context.text2,
                      letterSpacing: 0.3)),
            ],
          ),
          const SizedBox(height: 12),
          _buildInvRow(context, 'Price breaks prior higher high',
              'Opportunity missed — signal removed, coin reset.'),
          Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Divider(height: 1, color: context.border)),
          _buildInvRow(context, 'New GCDW cycle forms',
              'Signal expired — monitoring restarts for new setup.'),
        ],
      ),
    );
  }

  Widget _buildInvRow(BuildContext context, String title, String desc) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
                color: context.redDim, borderRadius: BorderRadius.circular(6)),
            child: const Center(
                child: Icon(Icons.close, size: 12, color: AppColors.red))),
        const SizedBox(width: 10),
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title,
              style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: context.text)),
          const SizedBox(height: 2),
          Text(desc,
              style:
                  TextStyle(fontSize: 11, color: context.text2, height: 1.45)),
        ])),
      ],
    );
  }

  Color _scoreColor(double score) {
    if (score >= 70) return AppColors.green;
    if (score >= 40) return AppColors.yellow;
    return AppColors.red;
  }

  /// Format quality check values: use K/M/B for large numbers, keep % and ratios as-is
  String _formatCheckValue(double value, String unit) {
    if (unit == '%' || unit == '% Buys' || unit == '% Top 5%') {
      return value.toStringAsFixed(2);
    }
    return WatchlistCoin.formatLargeNumber(value);
  }
}
