import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/widgets/alert_item.dart';
import '../../../core/providers/api_provider.dart';

class AlertsScreen extends ConsumerWidget {
  const AlertsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Alerts History'),
      ),
      body: ref.watch(alertsProvider).when(
            data: (alerts) {
              if (alerts.isEmpty) {
                return const Center(
                  child: Text('No alerts yet.'),
                );
              }
              return ListView.builder(
                itemCount: alerts.length,
                itemBuilder: (context, index) {
                  final alert = alerts[index];
                  return AlertItem(alert: alert);
                },
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(
              child: Text('Error loading alerts: $e'),
            ),
          ),
    );
  }
}

// Provider to fetch alerts
final alertsProvider = FutureProvider<List<dynamic>>((ref) {
  final api = ref.read(apiServiceProvider);
  return api.getAlerts();
});
