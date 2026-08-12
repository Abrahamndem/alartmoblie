import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../theme/app_theme.dart';

/// Reusable shimmer skeleton building blocks for premium loading states.
class ShimmerBox extends StatelessWidget {
  final double width;
  final double height;
  final double borderRadius;

  const ShimmerBox({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius = 6,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: context.surface2,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
    );
  }
}

/// A single watchlist row skeleton — matches the real coin row layout.
class WatchlistRowSkeleton extends StatelessWidget {
  const WatchlistRowSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      child: Row(
        children: [
          // Coin icon circle
          ShimmerBox(width: 38, height: 38, borderRadius: 19),
          const SizedBox(width: 12),
          // Name + subtitle
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ShimmerBox(width: 80, height: 14),
                const SizedBox(height: 6),
                ShimmerBox(width: 50, height: 10),
              ],
            ),
          ),
          // Mini chart placeholder
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: ShimmerBox(width: 60, height: 28, borderRadius: 4),
          ),
          // Price + change
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              ShimmerBox(width: 70, height: 14),
              const SizedBox(height: 6),
              ShimmerBox(width: 55, height: 22, borderRadius: 4),
            ],
          ),
        ],
      ),
    );
  }
}

/// Full watchlist loading skeleton — shows N shimmer rows.
class WatchlistSkeleton extends StatelessWidget {
  final int itemCount;
  const WatchlistSkeleton({super.key, this.itemCount = 6});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Shimmer.fromColors(
      baseColor: isDark ? const Color(0xFF1A1D23) : const Color(0xFFE0E0E0),
      highlightColor:
          isDark ? const Color(0xFF2A2D35) : const Color(0xFFF5F5F5),
      child: Column(
        children: List.generate(
          itemCount,
          (i) => Column(
            children: [
              const WatchlistRowSkeleton(),
              Divider(
                  height: 1, color: context.border, indent: 16, endIndent: 16),
            ],
          ),
        ),
      ),
    );
  }
}

/// Market overview card skeleton.
class MarketCardSkeleton extends StatelessWidget {
  const MarketCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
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
              ShimmerBox(width: 22, height: 22, borderRadius: 11),
              const SizedBox(width: 6),
              ShimmerBox(width: 70, height: 12),
            ],
          ),
          const Spacer(),
          ShimmerBox(width: 60, height: 14),
          const SizedBox(height: 4),
          ShimmerBox(width: 45, height: 14, borderRadius: 4),
        ],
      ),
    );
  }
}

/// Market overview skeleton row.
class MarketOverviewSkeleton extends StatelessWidget {
  const MarketOverviewSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SizedBox(
      height: 108,
      child: Shimmer.fromColors(
        baseColor: isDark ? const Color(0xFF1A1D23) : const Color(0xFFE0E0E0),
        highlightColor:
            isDark ? const Color(0xFF2A2D35) : const Color(0xFFF5F5F5),
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          children: const [
            MarketCardSkeleton(),
            SizedBox(width: 12),
            MarketCardSkeleton(),
            SizedBox(width: 12),
            MarketCardSkeleton(),
          ],
        ),
      ),
    );
  }
}

/// Coin details screen loading skeleton.
class CoinDetailsSkeleton extends StatelessWidget {
  const CoinDetailsSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Shimmer.fromColors(
      baseColor: isDark ? const Color(0xFF1A1D23) : const Color(0xFFE0E0E0),
      highlightColor:
          isDark ? const Color(0xFF2A2D35) : const Color(0xFFF5F5F5),
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ShimmerBox(width: 140, height: 20),
            const SizedBox(height: 8),
            ShimmerBox(width: 100, height: 12),
            const SizedBox(height: 16),
            ShimmerBox(width: 180, height: 32),
            const SizedBox(height: 8),
            ShimmerBox(width: 120, height: 14),
            const SizedBox(height: 24),
            // Stats row
            Row(
              children: [
                Expanded(
                    child: ShimmerBox(
                        width: double.infinity, height: 56, borderRadius: 10)),
                const SizedBox(width: 8),
                Expanded(
                    child: ShimmerBox(
                        width: double.infinity, height: 56, borderRadius: 10)),
                const SizedBox(width: 8),
                Expanded(
                    child: ShimmerBox(
                        width: double.infinity, height: 56, borderRadius: 10)),
              ],
            ),
            const SizedBox(height: 20),
            // Setup card
            ShimmerBox(width: double.infinity, height: 200, borderRadius: 16),
            const SizedBox(height: 14),
            ShimmerBox(width: double.infinity, height: 120, borderRadius: 16),
          ],
        ),
      ),
    );
  }
}
