import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app/app.dart';
import 'features/settings/presentation/providers/settings_provider.dart';
import 'features/weather/presentation/providers/weather_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize persistent SharedPreferences once before app boot
  final sharedPreferences = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides: [
        // Override the weather/local-storage shared preferences provider
        sharedPreferencesProvider.overrideWithValue(sharedPreferences),
        // Override the settings dedicated shared preferences provider
        settingsSharedPreferencesProvider.overrideWithValue(sharedPreferences),
      ],
      child: const AtmosApp(),
    ),
  );
}
