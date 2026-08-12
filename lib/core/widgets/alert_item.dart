import 'package:flutter/material.dart';
import 'coin_logo.dart';

class AlertItem extends StatelessWidget {
  final Map<String, dynamic> alert;

  const AlertItem({Key? key, required this.alert}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListTile(
        leading: CoinLogo(
          symbol: alert['symbol'] ?? 'BTC',
          size: 40,
        ),
        title: Text(
          '${alert['symbol']} / USDT',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Status: ${alert['status']}'),
            Text(
                'Triggered: ${alert['triggered_at']?.toString() ?? 'Unknown'}'),
            if (alert['quality_score'] != null)
              Text(
                  'Quality Score: ${alert['quality_score']?.toStringAsFixed(1)}'),
          ],
        ),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}
