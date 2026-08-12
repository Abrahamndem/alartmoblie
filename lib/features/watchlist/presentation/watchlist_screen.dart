import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/signal_dot.dart';
import '../../../core/widgets/mini_chart.dart';
import '../../../core/widgets/shimmer_skeleton.dart';
import '../../../core/widgets/empty_states.dart';
import '../../../core/widgets/coin_logo.dart';
import '../models/watchlist_coin.dart';
import '../providers/watchlist_provider.dart';

class WatchlistScreen extends ConsumerStatefulWidget {
  const WatchlistScreen({super.key});

  @override
  ConsumerState<WatchlistScreen> createState() => _WatchlistScreenState();
}

class _WatchlistScreenState extends ConsumerState<WatchlistScreen>
    with SingleTickerProviderStateMixin {
  int _selectedFilter = 0;
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _fadeAnimation =
        CurvedAnimation(parent: _fadeController, curve: Curves.easeOut);
    _fadeController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final watchlistState = ref.watch(watchlistProvider);
    final allCoins = watchlistState.coins;
    final activeSignals = ref.watch(activeSignalsProvider);

    ref.listen<WatchlistState>(watchlistProvider, (previous, next) {
      if (previous == null) return;
      for (final newCoin in next.coins) {
        final oldCoin = previous.coins.firstWhere(
            (c) => c.symbol == newCoin.symbol,
            orElse: () => newCoin);
        if (oldCoin.state != CoinSignalState.signalActive &&
            newCoin.state == CoinSignalState.signalActive) {
          _showNotificationBanner(newCoin);
        }
      }
    });

    List<WatchlistCoin> displayCoins;
    if (_selectedFilter == 1) {
      displayCoins = activeSignals;
    } else if (_selectedFilter == 2) {
      displayCoins = allCoins
          .where((c) => c.isBeingMonitored && !c.hasActiveSignal)
          .toList();
    } else {
      displayCoins = allCoins;
    }

    return Scaffold(
      appBar: _buildAppBar(context),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: RefreshIndicator(
          color: AppColors.yellow,
          backgroundColor: context.surface,
          onRefresh: () async {
            await ref.read(watchlistProvider.notifier).refresh();
          },
          child: _buildBody(
              context, watchlistState, allCoins, activeSignals, displayCoins),
        ),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    WatchlistState watchlistState,
    List<WatchlistCoin> allCoins,
    List<WatchlistCoin> activeSignals,
    List<WatchlistCoin> displayCoins,
  ) {
    // ─── Error State ───
    if (watchlistState.status == WatchlistStatus.error && allCoins.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(height: MediaQuery.of(context).size.height * 0.15),
          NetworkErrorState(
            message: watchlistState.errorMessage,
            onRetry: () => ref.read(watchlistProvider.notifier).refresh(),
          ),
        ],
      );
    }

    // ─── Loading State (first load, no cached data) ───
    if (watchlistState.status == WatchlistStatus.loading && allCoins.isEmpty) {
      return CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          const SliverToBoxAdapter(child: MarketOverviewSkeleton()),
          SliverToBoxAdapter(
            child: Padding(
              padding:
                  const EdgeInsets.only(left: 16, right: 16, top: 8, bottom: 4),
              child: _buildFilterSegments(0, 0, 0),
            ),
          ),
          SliverToBoxAdapter(child: _buildColumnHeader(context)),
          const SliverToBoxAdapter(child: WatchlistSkeleton(itemCount: 6)),
        ],
      );
    }

    // ─── Empty State ───
    if (allCoins.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(height: MediaQuery.of(context).size.height * 0.12),
          EmptyWatchlistState(onAddCoin: () => context.push('/add-coin')),
        ],
      );
    }

    // ─── Loaded State ───
    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        // ─── Market Overview Cards ───
        SliverToBoxAdapter(child: _buildMarketOverview(context, allCoins)),
        // ─── Active Signals Banner ───
        if (activeSignals.isNotEmpty)
          SliverToBoxAdapter(
              child: _buildActiveSignalsBanner(context, activeSignals)),
        // ─── Filter Tabs ───
        SliverToBoxAdapter(
          child: Padding(
            padding:
                const EdgeInsets.only(left: 16, right: 16, top: 8, bottom: 4),
            child: _buildFilterSegments(
              allCoins.length,
              activeSignals.length,
              allCoins
                  .where((c) => c.isBeingMonitored && !c.hasActiveSignal)
                  .length,
            ),
          ),
        ),
        // ─── Column Header ───
        SliverToBoxAdapter(child: _buildColumnHeader(context)),
        // ─── Coin List or Empty Filter ───
        if (displayCoins.isEmpty)
          SliverToBoxAdapter(
            child: EmptyFilterState(
              title: _selectedFilter == 1
                  ? 'No active signals'
                  : 'No coins monitoring',
              subtitle: _selectedFilter == 1
                  ? 'None of your coins currently have all 4H criteria met.'
                  : 'No coins are currently being scanned for setups.',
              icon: _selectedFilter == 1
                  ? Icons.bolt_outlined
                  : Icons.radar_outlined,
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.only(bottom: 100),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) =>
                    _buildCoinRow(context, displayCoins[index], index),
                childCount: displayCoins.length,
              ),
            ),
          ),
      ],
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      titleSpacing: 16,
      leadingWidth: 54,
      leading: Padding(
        padding: const EdgeInsets.only(left: 16.0),
        child: Center(
          child: Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                colors: [Color(0xFFFFAA00), Color(0xFFF3BA2F)],
              ),
            ),
            child: const Center(
              child: Text('AT',
                  style: TextStyle(
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF1E2329),
                      fontSize: 11)),
            ),
          ),
        ),
      ),
      title: GestureDetector(
        onTap: () => context.push('/add-coin'),
        child: Container(
          height: 36,
          decoration: BoxDecoration(
            color: context.surface2,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            children: [
              const SizedBox(width: 12),
              Icon(Icons.search, size: 18, color: context.text3),
              const SizedBox(width: 8),
              Text(
                'Search coins, pairs...',
                style: TextStyle(
                    fontSize: 13,
                    color: context.text3,
                    fontWeight: FontWeight.w500),
              ),
            ],
          ),
        ),
      ),
      actions: [
        IconButton(
          icon: Icon(Icons.delete_sweep, color: context.text, size: 22),
          onPressed: () {
            showDialog(
              context: context,
              builder: (context) => AlertDialog(
                backgroundColor: context.surface,
                title: const Text('Clear Watchlist'),
                content: const Text('Are you sure you want to remove all coins from your watchlist?'),
                actions: [
                  TextButton(
                    onPressed: () => context.pop(),
                    child: Text('Cancel', style: TextStyle(color: context.text2)),
                  ),
                  TextButton(
                    onPressed: () {
                      ref.read(watchlistProvider.notifier).clearCoins();
                      context.pop();
                    },
                    child: const Text('Clear All', style: TextStyle(color: AppColors.red)),
                  ),
                ],
              ),
            );
          },
        ),
        Stack(
          alignment: Alignment.center,
          children: [
            IconButton(
              icon:
                  Icon(Icons.notifications_none, color: context.text, size: 24),
              onPressed: () {},
            ),
            Positioned(
              top: 12,
              right: 12,
              child: Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: AppColors.red,
                  shape: BoxShape.circle,
                  border: Border.all(color: context.bg, width: 1.5),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(width: 4),
      ],
    );
  }

  Widget _buildMarketOverview(BuildContext context, List<WatchlistCoin> coins) {
    // Show top 3 coins with prices
    final topCoins =
        coins.where((c) => ['BTC', 'ETH', 'SOL'].contains(c.symbol)).toList();
    if (topCoins.isEmpty) return const SizedBox.shrink();

    return SizedBox(
      height: 108,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        itemCount: topCoins.length,
        itemBuilder: (ctx, i) {
          final coin = topCoins[i];
          return Padding(
            padding: EdgeInsets.only(right: i < topCoins.length - 1 ? 12 : 0),
            child: _buildMarketCard(context, coin),
          );
        },
      ),
    );
  }

  Widget _buildMarketCard(BuildContext context, WatchlistCoin coin) {
    final isPositive = coin.isPositiveChange;
    final changeColor = isPositive ? AppColors.green : AppColors.red;

    return Container(
      width: 160,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: context.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: context.border, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CoinLogo(symbol: coin.symbol, size: 22),
              const SizedBox(width: 6),
              Text(
                '${coin.symbol}/USDT',
                style:
                    const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const Spacer(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    coin.formattedPrice,
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: changeColor),
                  ),
                  const SizedBox(height: 2),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: changeColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      coin.formattedChange,
                      style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: changeColor),
                    ),
                  ),
                ],
              ),
              if (coin.sparklineData.isNotEmpty)
                MiniChart(
                    data: coin.sparklineData,
                    color: changeColor,
                    isPositive: isPositive),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActiveSignalsBanner(
      BuildContext context, List<WatchlistCoin> active) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.yellow.withValues(alpha: 0.08),
            AppColors.yellow.withValues(alpha: 0.03),
          ],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.yellow.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: AppColors.yellow.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Center(
                child: Icon(Icons.bolt, color: AppColors.yellow, size: 18)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${active.length} Active Signal${active.length > 1 ? 's' : ''}',
                  style: const TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w700),
                ),
                Text(
                  active.map((c) => c.symbol).join(', '),
                  style: TextStyle(fontSize: 11, color: context.text2),
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right, color: context.text3, size: 20),
        ],
      ),
    );
  }

  Widget _buildFilterSegments(int total, int active, int monitoring) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _buildSegment('All', total, 0),
          const SizedBox(width: 8),
          _buildSegment('Active', active, 1),
          const SizedBox(width: 8),
          _buildSegment('Monitoring', monitoring, 2),
        ],
      ),
    );
  }

  Widget _buildSegment(String text, int count, int index) {
    final isSelected = _selectedFilter == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedFilter = index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? context.surface2 : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Text(
              text,
              style: TextStyle(
                fontSize: 14,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                color: isSelected ? context.text : context.text2,
              ),
            ),
            if (count > 0) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.yellow.withValues(alpha: 0.15)
                      : context.surface2,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  count.toString(),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: isSelected ? AppColors.yellow : context.text3,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildColumnHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Row(
        children: [
          SizedBox(
            width: 48,
            child: Text('Coin',
                style: TextStyle(
                    fontSize: 11,
                    color: context.text3,
                    fontWeight: FontWeight.w600)),
          ),
          const Spacer(),
          SizedBox(
            width: 80,
            child: Center(
                child: Text('Chart',
                    style: TextStyle(
                        fontSize: 11,
                        color: context.text3,
                        fontWeight: FontWeight.w600))),
          ),
          SizedBox(
            width: 100,
            child: Align(
              alignment: Alignment.centerRight,
              child: Text('Price / 24h',
                  style: TextStyle(
                      fontSize: 11,
                      color: context.text3,
                      fontWeight: FontWeight.w600)),
            ),
          ),
        ],
      ),
    );
  }

  Color _getIconColor(String symbol) {
    const colors = {
      'BTC': Color(0xFFF7931A),
      'ETH': Color(0xFF627EEA),
      'PEPE': AppColors.green,
      'DOGE': Color(0xFFC3A634),
      'BONK': Color(0xFFFF6B35),
      'SOL': Color(0xFF9945FF),
      'XRP': Color(0xFF23292F),
      'ADA': Color(0xFF0033AD),
      'AVAX': Color(0xFFE84142),
      'LINK': Color(0xFF2A5ADA),
    };
    return colors[symbol] ?? AppColors.ci1;
  }

  String _getCoinName(String symbol) {
    const names = {
      'BTC': 'Bitcoin',
      'ETH': 'Ethereum',
      'PEPE': 'Pepe',
      'DOGE': 'Dogecoin',
      'BONK': 'Bonk',
      'SOL': 'Solana',
      'XRP': 'Ripple',
      'ADA': 'Cardano',
      'AVAX': 'Avalanche',
      'LINK': 'Chainlink',
    };
    return names[symbol] ?? symbol;
  }

  String _getStateLabel(CoinSignalState state, {List<String> criteriaIds = const ['gcdw_sar_cloud']}) {
    final isCriteria2 = criteriaIds.length == 1 && criteriaIds.contains('gcdw_bearish_trigger');
    switch (state) {
      case CoinSignalState.signalActive:
        return 'SIGNAL';
      case CoinSignalState.setupPhase:
        return isCriteria2 ? 'GCDW' : 'SETUP';
      case CoinSignalState.redDetected:
        return isCriteria2 ? '' : 'RED';
      case CoinSignalState.waitingRed:
        return isCriteria2 ? '' : 'WAIT';
      default:
        return '';
    }
  }

  void _showNotificationBanner(WatchlistCoin coin) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: const BoxDecoration(
                  color: AppColors.yellow, shape: BoxShape.circle),
              child: const Icon(Icons.bolt, size: 16, color: Color(0xFF1E2329)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Signal Confirmed: ${coin.symbol}',
                      style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          fontSize: 13)),
                  const Text('All 4H criteria met. Tap to view details.',
                      style: TextStyle(fontSize: 11, color: Colors.white70)),
                ],
              ),
            ),
          ],
        ),
        backgroundColor: context.surface2,
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.only(
            bottom: MediaQuery.of(context).size.height - 140,
            left: 16,
            right: 16),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: AppColors.yellow.withValues(alpha: 0.3))),
        duration: const Duration(seconds: 4),
        action: SnackBarAction(
            label: 'View',
            textColor: AppColors.yellow,
            onPressed: () => context.push('/coin/${coin.symbol}')),
      ),
    );
  }

  void _showCoinOptionsModal(WatchlistCoin coin) {
    final report = ref.read(qualityReportProvider(coin.symbol)).valueOrNull;
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
            backgroundColor: Colors.transparent,
            insetPadding:
                const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: context.surface,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CoinLogo(symbol: coin.symbol, size: 40),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${coin.symbol} / USDT',
                                style: const TextStyle(
                                    fontSize: 18, fontWeight: FontWeight.bold)),
                            Text(_getCoinName(coin.symbol),
                                style: TextStyle(
                                    fontSize: 12, color: context.text2)),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: coin.state == CoinSignalState.signalActive
                              ? AppColors.yellow.withValues(alpha: 0.2)
                              : context.surface2,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          _getStateLabel(coin.state, criteriaIds: coin.criteriaIds).isNotEmpty
                              ? _getStateLabel(coin.state, criteriaIds: coin.criteriaIds)
                              : 'IDLE',
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 10,
                              color: coin.state == CoinSignalState.signalActive
                                  ? AppColors.yellow
                                  : context.text2),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  const Text('Criteria Summary',
                      style:
                          TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 12),
                  if (!(coin.criteriaIds.length == 1 && coin.criteriaIds.contains('gcdw_bearish_trigger')))
                    _buildModalCriteriaRow(
                        'Red GCDW detected',
                        coin.state != CoinSignalState.idle &&
                            coin.state != CoinSignalState.waitingRed),
                  _buildModalCriteriaRow(
                      (coin.criteriaIds.length == 1 && coin.criteriaIds.contains('gcdw_bearish_trigger')) ? 'GCDW turns Green' : 'Red → Green transition',
                      coin.state == CoinSignalState.setupPhase ||
                          coin.state == CoinSignalState.signalActive),
                  _buildModalCriteriaRow((coin.criteriaIds.length == 1 && coin.criteriaIds.contains('gcdw_bearish_trigger')) ? 'Bearish SAR ∩ 25 SMA Break' : 'Bearish SAR ∩ Cloud',
                      coin.state == CoinSignalState.signalActive),
                  const SizedBox(height: 24),
                  if (report != null) ...[
                    const Text('Quality Overview',
                        style: TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        SizedBox(
                          width: 54,
                          height: 54,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              CircularProgressIndicator(
                                  value: report.overallScore / 100,
                                  strokeWidth: 5,
                                  color: report.overallScore >= 70
                                      ? AppColors.green
                                      : (report.overallScore >= 40
                                          ? AppColors.yellow
                                          : AppColors.red)),
                              Text(report.overallScore.toStringAsFixed(0),
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                      color: report.overallScore >= 70
                                          ? AppColors.green
                                          : (report.overallScore >= 40
                                              ? AppColors.yellow
                                              : AppColors.red))),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Text(
                              '${report.passedCount} out of ${report.checks.length} checks passed. This score is informational only.',
                              style: TextStyle(
                                  fontSize: 12,
                                  color: context.text2,
                                  height: 1.4)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                  ],
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        ref
                            .read(watchlistProvider.notifier)
                            .removeCoin(coin.symbol);
                        context.pop();
                      },
                      icon: const Icon(Icons.delete_outline,
                          color: Colors.white, size: 20),
                      label: const Text('Remove from Watchlist',
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.red.withValues(alpha: 0.8),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                        elevation: 0,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ));
      },
    );
  }

  Widget _buildModalCriteriaRow(String text, bool isMet) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(isMet ? Icons.check_circle : Icons.radio_button_unchecked,
              size: 18, color: isMet ? AppColors.green : context.text3),
          const SizedBox(width: 10),
          Text(text,
              style: TextStyle(
                  fontSize: 13,
                  color: isMet ? context.text : context.text2,
                  fontWeight: isMet ? FontWeight.w600 : FontWeight.w400)),
        ],
      ),
    );
  }

  Widget _buildCoinRow(BuildContext context, WatchlistCoin coin, int index) {
    final isActive = coin.state == CoinSignalState.signalActive;
    final changeColor = coin.isPositiveChange ? AppColors.green : AppColors.red;
    final chartData = coin.sparklineData.isNotEmpty
        ? coin.sparklineData
        : (coin.isPositiveChange
            ? [1.0, 1.2, 1.1, 1.5, 2.0, 2.5, 2.3, 3.0]
            : [3.0, 2.8, 2.5, 2.6, 2.2, 2.0, 1.8, 1.5]);

    return GestureDetector(
      onTap: () => context.push('/coin/${coin.symbol}'),
      onLongPress: () => _showCoinOptionsModal(coin),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        decoration: BoxDecoration(
          color: isActive
              ? AppColors.yellow.withValues(alpha: 0.04)
              : Colors.transparent,
          border: Border(bottom: BorderSide(color: context.border, width: 0.5)),
        ),
        child: Row(
          children: [
            // ─── Coin Icon ───
            Stack(
              children: [
                CoinLogo(symbol: coin.symbol, size: 38),
                if (coin.state != CoinSignalState.idle)
                  Positioned(
                    right: -1,
                    bottom: -1,
                    child: Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: context.bg,
                      ),
                      child: Center(child: SignalDot(state: coin.state, criteriaIds: coin.criteriaIds)),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 12),
            // ─── Name + State ───
            Expanded(
              flex: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(coin.symbol,
                          style: const TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 15)),
                      Text('/USDT',
                          style: TextStyle(
                              fontSize: 11,
                              color: context.text3,
                              fontWeight: FontWeight.w500)),
                      if (_getStateLabel(coin.state, criteriaIds: coin.criteriaIds).isNotEmpty) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 5, vertical: 2),
                          decoration: BoxDecoration(
                            color: isActive
                                ? AppColors.yellow.withValues(alpha: 0.12)
                                : coin.state == CoinSignalState.setupPhase
                                    ? AppColors.green.withValues(alpha: 0.12)
                                    : coin.state == CoinSignalState.redDetected
                                        ? AppColors.red.withValues(alpha: 0.12)
                                        : context.surface2,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            _getStateLabel(coin.state, criteriaIds: coin.criteriaIds),
                            style: TextStyle(
                              fontSize: 8,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.3,
                              color: isActive
                                  ? AppColors.yellow
                                  : coin.state == CoinSignalState.setupPhase
                                      ? AppColors.green
                                      : coin.state == CoinSignalState.redDetected
                                          ? AppColors.red
                                          : context.text3,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    _getCoinName(coin.symbol),
                    style: TextStyle(
                        fontSize: 12,
                        color: context.text3,
                        fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
            // ─── Mini Chart ───
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: MiniChart(
                data: chartData,
                color: changeColor,
                isPositive: coin.isPositiveChange,
              ),
            ),
            // ─── Price + Change ───
            SizedBox(
              width: 95,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    coin.formattedPrice,
                    style: const TextStyle(
                        fontSize: 14, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: changeColor,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      coin.formattedChange,
                      style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
