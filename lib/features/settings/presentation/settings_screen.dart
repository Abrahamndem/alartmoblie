import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:alarttrade/core/providers/settings_provider.dart';
import 'package:alarttrade/core/theme/app_theme.dart';
import 'package:alarttrade/core/theme/theme_provider.dart';
import 'package:alarttrade/core/constants/app_colors.dart';
import 'package:alarttrade/features/auth/providers/auth_provider.dart';
import 'package:alarttrade/features/settings/providers/notification_settings_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  static const List<MapEntry<String, String>> _indicators = [
    MapEntry('parabolic_sar', 'Bearish Parabolic SAR Dots'),
    MapEntry('ichimoku', 'Ichimoku Cloud'),
    MapEntry('t_line_ema', 'T‑Line EMA'),
    MapEntry('short_ema', 'Short EMA'),
    MapEntry('medium_ema', 'Medium EMA'),
    MapEntry('long_ema', 'Long EMA'),
    MapEntry('sma_20', 'SMA 20'),
    MapEntry('bollinger', 'Bollinger Bands'),
    MapEntry('plot_background', 'Plot Background Shading'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final enabled = ref.watch(settingsProvider);
    final themeMode = ref.watch(themeModeProvider);
    final authState = ref.watch(authProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          // ─── Profile Section ───
          _buildSectionHeader(context, 'PROFILE'),
          _buildProfileCard(context, authState, ref),
          const SizedBox(height: 16),

          // ─── Appearance Section ───
          _buildSectionHeader(context, 'APPEARANCE'),
          _buildCard(context, [
            _buildThemeTile(context, ref, themeMode),
          ]),
          const SizedBox(height: 16),

          // ─── Chart Indicators ───
          _buildSectionHeader(context, 'CHART INDICATORS'),
          _buildCard(
            context,
            _indicators.asMap().entries.map((e) {
              final entry = _indicators[e.key];
              final isOn = enabled.contains(entry.key);
              return _buildSwitchTile(
                context,
                entry.value,
                Icons.show_chart,
                isOn,
                (v) => ref.read(settingsProvider.notifier).toggle(entry.key),
                showDivider: e.key < _indicators.length - 1,
              );
            }).toList(),
          ),
          const SizedBox(height: 16),

          // ─── Notifications ───
          _buildSectionHeader(context, 'NOTIFICATIONS'),
          Consumer(
            builder: (context, ref, _) {
              final notifAsync = ref.watch(notificationSettingsProvider);
              final notifs = notifAsync.value ?? const NotificationPrefs();
              
              return _buildCard(context, [
                _buildSwitchTile(
                  context,
                  'Push Notifications',
                  Icons.notifications_active_outlined,
                  notifs.pushEnabled,
                  (v) => ref.read(notificationSettingsProvider.notifier).updatePref(pushEnabled: v),
                  showDivider: true,
                ),
                _buildSwitchTile(
                  context,
                  'Signal Alerts',
                  Icons.bolt_outlined,
                  notifs.signalsEnabled,
                  (v) => ref.read(notificationSettingsProvider.notifier).updatePref(signalsEnabled: v),
                  showDivider: true,
                ),
                _buildSwitchTile(
                  context,
                  'Price Alerts',
                  Icons.trending_up,
                  notifs.priceAlertsEnabled,
                  (v) => ref.read(notificationSettingsProvider.notifier).updatePref(priceAlertsEnabled: v),
                  showDivider: false,
                ),
              ]);
            },
          ),
          const SizedBox(height: 16),

          // ─── About ───
          _buildSectionHeader(context, 'ABOUT'),
          _buildCard(context, [
            _buildInfoTile(context, 'Version', '1.0.0',
                Icons.info_outline, true),
            _buildInfoTile(context, 'Scanner Timeframe', '4H',
                Icons.access_time, true),
            _buildInfoTile(context, 'Exchange', 'Binance Spot',
                Icons.currency_exchange, false),
          ]),
          const SizedBox(height: 16),

          // ─── Logout ───
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: OutlinedButton.icon(
              onPressed: () {
                ref.read(authProvider.notifier).logout();
              },
              icon: const Icon(Icons.logout, color: AppColors.red, size: 18),
              label: const Text('Log Out',
                  style: TextStyle(
                      color: AppColors.red, fontWeight: FontWeight.w700)),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                side: BorderSide(
                    color: AppColors.red.withValues(alpha: 0.3)),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
      child: Text(title,
          style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: context.text3,
              letterSpacing: 0.8)),
    );
  }

  Widget _buildCard(BuildContext context, List<Widget> children) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: context.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: context.border, width: 0.5),
      ),
      child: Column(children: children),
    );
  }

  Widget _buildProfileCard(
      BuildContext context, AuthState authState, WidgetRef ref) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: context.border, width: 0.5),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [Color(0xFFFFAA00), Color(0xFFF3BA2F)],
              ),
            ),
            child: Center(
              child: Text(
                (authState.userName ?? 'U').substring(0, 1).toUpperCase(),
                style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF1E2329),
                    fontSize: 20),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(authState.userName ?? 'User',
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                Text(authState.userEmail ?? '',
                    style: TextStyle(fontSize: 12, color: context.text3)),
              ],
            ),
          ),
          Icon(Icons.chevron_right, color: context.text3, size: 20),
        ],
      ),
    );
  }

  Widget _buildThemeTile(
      BuildContext context, WidgetRef ref, ThemeMode mode) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Icon(Icons.dark_mode_outlined, color: context.text2, size: 20),
          const SizedBox(width: 12),
          const Expanded(
            child: Text('Theme',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
          ),
          _buildThemeChip(context, ref, 'Dark', ThemeMode.dark, mode),
          const SizedBox(width: 6),
          _buildThemeChip(context, ref, 'Light', ThemeMode.light, mode),
          const SizedBox(width: 6),
          _buildThemeChip(context, ref, 'Auto', ThemeMode.system, mode),
        ],
      ),
    );
  }

  Widget _buildThemeChip(BuildContext context, WidgetRef ref, String label,
      ThemeMode value, ThemeMode current) {
    final isActive = current == value;
    return GestureDetector(
      onTap: () => ref.read(themeModeProvider.notifier).setTheme(value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isActive
              ? AppColors.yellow.withValues(alpha: 0.15)
              : context.surface2,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
              color: isActive
                  ? AppColors.yellow.withValues(alpha: 0.4)
                  : Colors.transparent),
        ),
        child: Text(label,
            style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: isActive ? AppColors.yellow : context.text3)),
      ),
    );
  }

  Widget _buildSwitchTile(BuildContext context, String title, IconData icon,
      bool value, ValueChanged<bool> onChanged,
      {required bool showDivider}) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              Icon(icon, color: context.text2, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Text(title,
                    style: const TextStyle(
                        fontSize: 14, fontWeight: FontWeight.w600)),
              ),
              Switch.adaptive(
                value: value,
                onChanged: onChanged,
                activeTrackColor: AppColors.yellow,
              ),
            ],
          ),
        ),
        if (showDivider)
          Divider(height: 1, color: context.border, indent: 48, endIndent: 16),
      ],
    );
  }

  Widget _buildInfoTile(BuildContext context, String label, String value,
      IconData icon, bool showDivider) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Icon(icon, color: context.text2, size: 20),
              const SizedBox(width: 12),
              Text(label,
                  style: const TextStyle(
                      fontSize: 14, fontWeight: FontWeight.w600)),
              const Spacer(),
              Text(value,
                  style: TextStyle(
                      fontSize: 13,
                      color: context.text3,
                      fontWeight: FontWeight.w500)),
            ],
          ),
        ),
        if (showDivider)
          Divider(height: 1, color: context.border, indent: 48, endIndent: 16),
      ],
    );
  }
}
