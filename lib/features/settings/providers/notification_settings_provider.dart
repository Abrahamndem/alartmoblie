import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:alarttrade/core/network/api_service.dart';

class NotificationPrefs {
  final bool pushEnabled;
  final bool signalsEnabled;
  final bool priceAlertsEnabled;

  const NotificationPrefs({
    this.pushEnabled = true,
    this.signalsEnabled = true,
    this.priceAlertsEnabled = false,
  });

  factory NotificationPrefs.fromJson(Map<String, dynamic> json) {
    return NotificationPrefs(
      pushEnabled: json['push_enabled'] ?? true,
      signalsEnabled: json['signals_enabled'] ?? true,
      priceAlertsEnabled: json['price_alerts_enabled'] ?? false,
    );
  }
}

class NotificationSettingsNotifier extends AsyncNotifier<NotificationPrefs> {
  @override
  Future<NotificationPrefs> build() async {
    return _fetchPrefs();
  }

  Future<NotificationPrefs> _fetchPrefs() async {
    final api = ApiService();
    try {
      final response = await api.getNotificationPrefs();
      return NotificationPrefs.fromJson(response);
    } catch (e) {
      // Fallback
      return const NotificationPrefs();
    }
  }

  Future<void> updatePref({
    bool? pushEnabled,
    bool? signalsEnabled,
    bool? priceAlertsEnabled,
  }) async {
    final api = ApiService();
    
    // Optimistic update
    final current = state.value ?? const NotificationPrefs();
    state = AsyncData(NotificationPrefs(
      pushEnabled: pushEnabled ?? current.pushEnabled,
      signalsEnabled: signalsEnabled ?? current.signalsEnabled,
      priceAlertsEnabled: priceAlertsEnabled ?? current.priceAlertsEnabled,
    ));

    try {
      final data = <String, dynamic>{};
      if (pushEnabled != null) data['push_enabled'] = pushEnabled;
      if (signalsEnabled != null) data['signals_enabled'] = signalsEnabled;
      if (priceAlertsEnabled != null) data['price_alerts_enabled'] = priceAlertsEnabled;

      await api.updateNotificationPrefs(data);
    } catch (e) {
      // Revert on failure
      state = AsyncData(current);
    }
  }
}

final notificationSettingsProvider = AsyncNotifierProvider<NotificationSettingsNotifier, NotificationPrefs>(
  () => NotificationSettingsNotifier(),
);
