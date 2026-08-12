import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class CoinLogo extends StatelessWidget {
  final String symbol;
  final double size;

  const CoinLogo({
    super.key,
    required this.symbol,
    this.size = 24.0,
  });

  @override
  Widget build(BuildContext context) {
    // Extract base asset from pairs like BTCUSDT -> BTC
    final baseAsset = symbol.replaceAll('USDT', '').replaceAll('PERP', '');
    
    return CircleAvatar(
      radius: size / 2,
      backgroundColor: context.surface,
      backgroundImage: NetworkImage(
          'https://cdn.jsdelivr.net/gh/atomiclabs/cryptocurrency-icons@1a63530be6e374711a8554f31b17e4cb92c25fa5/128/color/${baseAsset.toLowerCase()}.png'),
      onBackgroundImageError: (_, __) {},
      child: Text(
        baseAsset.isNotEmpty ? baseAsset.substring(0, 1) : '?',
        style: TextStyle(
          fontSize: size * 0.4,
          fontWeight: FontWeight.w700,
          color: context.text,
        ),
      ),
    );
  }
}
