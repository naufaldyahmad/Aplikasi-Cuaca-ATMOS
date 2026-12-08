import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../features/settings/presentation/providers/settings_provider.dart';
import '../theme/app_theme.dart';
import 'main_navigation_shell.dart';

class AtmosApp extends ConsumerWidget {
  const AtmosApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // settingsProvider is a NotifierProvider<SettingsNotifier, SettingsState>
    // ref.watch returns SettingsState directly — no .state needed.
    final settingsState = ref.watch(settingsProvider);

    return MaterialApp(
      title: 'ATMOS Weather',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: settingsState.themeMode,
      home: const MainNavigationShell(),
    );
  }
}
