import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../watchlist/models/watchlist_coin.dart';
import '../../watchlist/providers/watchlist_provider.dart';

class ScannerScreen extends ConsumerWidget {
  const ScannerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final allCoins = ref.watch(watchlistCoinsProvider);
    final activeSignals = ref.watch(activeSignalsProvider);
    final scanningCoins =
        allCoins.where((c) => c.state != CoinSignalState.idle).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Scanner Engine',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ─── Status Card ───
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: context.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: context.border),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withValues(alpha: 0.2),
                      blurRadius: 10,
                      offset: const Offset(0, 4)),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Engine Status',
                              style: TextStyle(
                                  color: context.text2,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600)),
                          const SizedBox(height: 4),
                          const Row(
                            children: [
                              Icon(Icons.circle,
                                  color: AppColors.green, size: 10),
                              SizedBox(width: 6),
                              Text('ACTIVE',
                                  style: TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 16,
                                      color: AppColors.green)),
                            ],
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                            color: AppColors.yellow.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12)),
                        child: const Row(
                          children: [
                            Icon(Icons.timer_outlined,
                                color: AppColors.yellow, size: 16),
                            SizedBox(width: 6),
                            Text('4H Timeframe',
                                style: TextStyle(
                                    color: AppColors.yellow,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 12)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildMetric(
                          context, 'Total Pairs', allCoins.length.toString()),
                      _buildMetric(context, 'Monitoring',
                          scanningCoins.length.toString()),
                      _buildMetric(context, 'Active Signals',
                          activeSignals.length.toString(),
                          color: AppColors.yellow),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            const Text('Next Scan Cycle',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: context.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: context.border, width: 0.5),
              ),
              child: Row(
                children: [
                  const Icon(Icons.sync, color: AppColors.yellow, size: 28),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Approximately 1h 24m remaining',
                            style: TextStyle(
                                fontWeight: FontWeight.w700, fontSize: 14)),
                        const SizedBox(height: 4),
                        Text('Fetching fresh Kline data for all pairs',
                            style:
                                TextStyle(color: context.text2, fontSize: 12)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            const Text('Recent Discoveries',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            if (activeSignals.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 32),
                child: Center(
                  child: Text('No recent signals found.',
                      style: TextStyle(color: context.text3)),
                ),
              )
            else
              ...activeSignals
                  .map((coin) => _buildDiscoveryRow(context, coin.symbol)),
          ],
        ),
      ),
    );
  }

  Widget _buildMetric(BuildContext context, String label, String value,
      {Color? color}) {
    return Column(
      children: [
        Text(value,
            style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w900,
                color: color ?? context.text)),
        const SizedBox(height: 4),
        Text(label,
            style: TextStyle(
                fontSize: 11,
                color: context.text2,
                fontWeight: FontWeight.w600)),
      ],
    );
  }

  Widget _buildDiscoveryRow(BuildContext context, String symbol) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.border, width: 0.5),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
                color: AppColors.green.withValues(alpha: 0.1),
                shape: BoxShape.circle),
            child: const Icon(Icons.check, color: AppColors.green, size: 16),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('$symbol/USDT',
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 15)),
                const SizedBox(height: 2),
                Text('Signal confirmed by Quality Engine',
                    style: TextStyle(fontSize: 12, color: context.text2)),
              ],
            ),
          ),
          Text('Just now',
              style: TextStyle(
                  fontSize: 11,
                  color: context.text3,
                  fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
