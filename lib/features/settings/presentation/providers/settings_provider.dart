import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/utils/unit_converter.dart';

class SettingsState {
  final ThemeMode themeMode;
  final TemperatureUnit temperatureUnit;
  final WindSpeedUnit windSpeedUnit;

  const SettingsState({
    this.themeMode = ThemeMode.dark,
    this.temperatureUnit = TemperatureUnit.celsius,
    this.windSpeedUnit = WindSpeedUnit.kmh,
  });

  SettingsState copyWith({
    ThemeMode? themeMode,
    TemperatureUnit? temperatureUnit,
    WindSpeedUnit? windSpeedUnit,
  }) {
    return SettingsState(
      themeMode: themeMode ?? this.themeMode,
      temperatureUnit: temperatureUnit ?? this.temperatureUnit,
      windSpeedUnit: windSpeedUnit ?? this.windSpeedUnit,
    );
  }
}

/// Riverpod 3.x Notifier-based settings manager.
/// Replaces the old ChangeNotifier approach to be compatible
/// with flutter_riverpod ^3.0 without needing legacy imports.
class SettingsNotifier extends Notifier<SettingsState> {
  static const String _keyTheme = 'setting_theme_mode';
  static const String _keyTempUnit = 'setting_temp_unit';
  static const String _keyWindUnit = 'setting_wind_unit';

  SharedPreferences get _prefs => ref.read(settingsSharedPreferencesProvider);

  @override
  SettingsState build() {
    final prefs = ref.read(settingsSharedPreferencesProvider);
    final themeIndex = prefs.getInt(_keyTheme) ?? 2; // 2 = ThemeMode.dark
    final tempIndex = prefs.getInt(_keyTempUnit) ?? 0;
    final windIndex = prefs.getInt(_keyWindUnit) ?? 0;

    return SettingsState(
      themeMode: ThemeMode.values[themeIndex.clamp(0, ThemeMode.values.length - 1)],
      temperatureUnit: TemperatureUnit.values[tempIndex.clamp(0, TemperatureUnit.values.length - 1)],
      windSpeedUnit: WindSpeedUnit.values[windIndex.clamp(0, WindSpeedUnit.values.length - 1)],
    );
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    await _prefs.setInt(_keyTheme, mode.index);
  }

  Future<void> setTemperatureUnit(TemperatureUnit unit) async {
    state = state.copyWith(temperatureUnit: unit);
    await _prefs.setInt(_keyTempUnit, unit.index);
  }

  Future<void> setWindSpeedUnit(WindSpeedUnit unit) async {
    state = state.copyWith(windSpeedUnit: unit);
    await _prefs.setInt(_keyWindUnit, unit.index);
  }
}

// Provider for SharedPreferences — overridden at startup in main.dart
final settingsSharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('Must be overridden via ProviderScope');
});

final settingsProvider = NotifierProvider<SettingsNotifier, SettingsState>(
  SettingsNotifier.new,
);
