import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsNotifier extends StateNotifier<Set<String>> {
  SettingsNotifier() : super(const {}) {
    _load();
  }

  static const _key = 'enabled_indicators';

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String>? list = prefs.getStringList(_key);
    if (list != null) state = Set.from(list);
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, state.toList());
  }

  void toggle(String indicator) {
    if (state.contains(indicator)) {
      state = Set.from(state)..remove(indicator);
    } else {
      state = Set.from(state)..add(indicator);
    }
    _save();
  }

  bool isEnabled(String indicator) => state.contains(indicator);
  Set<String> get enabledIndicators => Set.from(state);
}

final settingsProvider = StateNotifierProvider<SettingsNotifier, Set<String>>(
    (ref) => SettingsNotifier());
