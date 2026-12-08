import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/utils/unit_converter.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_typography.dart';
import '../../../weather/domain/entities/weather_location.dart';
import '../../../weather/presentation/providers/weather_provider.dart';
import '../providers/settings_provider.dart';

/// Screen allowing configuration of themes, measurement units, default locations, and cache clearing
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryTextColor = isDark ? AppColors.darkPrimaryText : AppColors.lightPrimaryText;
    final secondaryTextColor = isDark ? AppColors.darkSecondaryText : AppColors.lightSecondaryText;
    final surfaceColor = isDark ? AppColors.darkPrimarySurface : AppColors.lightPrimarySurface;
    final elevatedColor = isDark ? AppColors.darkElevatedSurface : AppColors.lightElevatedSurface;

    final settingsState = ref.watch(settingsProvider);
    final settingsNotifier = ref.read(settingsProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Pengaturan',
          style: AppTypography.screenTitle(primaryTextColor),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          children: [
            // Section: Tampilan (Theme)
            _buildSectionHeader('TAMPILAN', secondaryTextColor),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: surfaceColor,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: elevatedColor, width: 1),
              ),
              child: Column(
                children: [
                  RadioListTile<ThemeMode>(
                    title: Text('Mode Gelap (Direkomendasikan)', style: AppTypography.body(primaryTextColor)),
                    value: ThemeMode.dark,
                    groupValue: settingsState.themeMode,
                    activeColor: AppColors.accent,
                    onChanged: (mode) => settingsNotifier.setThemeMode(mode!),
                  ),
                  Divider(color: elevatedColor, height: 1),
                  RadioListTile<ThemeMode>(
                    title: Text('Mode Terang', style: AppTypography.body(primaryTextColor)),
                    value: ThemeMode.light,
                    groupValue: settingsState.themeMode,
                    activeColor: AppColors.accent,
                    onChanged: (mode) => settingsNotifier.setThemeMode(mode!),
                  ),
                  Divider(color: elevatedColor, height: 1),
                  RadioListTile<ThemeMode>(
                    title: Text('Ikuti Sistem Perangkat', style: AppTypography.body(primaryTextColor)),
                    value: ThemeMode.system,
                    groupValue: settingsState.themeMode,
                    activeColor: AppColors.accent,
                    onChanged: (mode) => settingsNotifier.setThemeMode(mode!),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Section: Satuan Pengukuran
            _buildSectionHeader('SATUAN PENGUKURAN', secondaryTextColor),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: surfaceColor,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: elevatedColor, width: 1),
              ),
              child: Column(
                children: [
                  // Temperature Unit Switch
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Satuan Suhu', style: AppTypography.body(primaryTextColor)),
                        SegmentedButton<TemperatureUnit>(
                          segments: const [
                            ButtonSegment(value: TemperatureUnit.celsius, label: Text('°C')),
                            ButtonSegment(value: TemperatureUnit.fahrenheit, label: Text('°F')),
                          ],
                          selected: {settingsState.temperatureUnit},
                          onSelectionChanged: (set) {
                            settingsNotifier.setTemperatureUnit(set.first);
                          },
                        ),
                      ],
                    ),
                  ),
                  Divider(color: elevatedColor, height: 1),
                  // Wind Unit Switch
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Kecepatan Angin', style: AppTypography.body(primaryTextColor)),
                        SegmentedButton<WindSpeedUnit>(
                          segments: const [
                            ButtonSegment(value: WindSpeedUnit.kmh, label: Text('km/h')),
                            ButtonSegment(value: WindSpeedUnit.mph, label: Text('mph')),
                          ],
                          selected: {settingsState.windSpeedUnit},
                          onSelectionChanged: (set) {
                            settingsNotifier.setWindSpeedUnit(set.first);
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Section: Preferensi Data & Cache
            _buildSectionHeader('PREFERENSI & CACHE', secondaryTextColor),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: surfaceColor,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: elevatedColor, width: 1),
              ),
              child: Column(
                children: [
                  ListTile(
                    title: Text('Kembalikan ke Kota Default', style: AppTypography.body(primaryTextColor)),
                    subtitle: Text('Makassar, Indonesia', style: AppTypography.caption(secondaryTextColor)),
                    trailing: const Icon(Icons.restore_rounded, color: AppColors.accent),
                    onTap: () {
                      const defaultLoc = WeatherLocation(
                        id: 1636722,
                        name: ApiConstants.defaultCityName,
                        latitude: ApiConstants.defaultLatitude,
                        longitude: ApiConstants.defaultLongitude,
                        country: ApiConstants.defaultCountry,
                        admin1: ApiConstants.defaultAdmin,
                      );
                      ref.read(weatherNotifierProvider.notifier).loadWeather(
                            location: defaultLoc,
                            forceRefresh: true,
                          );
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Lokasi direset ke Makassar, Indonesia'),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    },
                  ),
                  Divider(color: elevatedColor, height: 1),
                  ListTile(
                    title: Text('Bersihkan Cache Cuaca', style: AppTypography.body(primaryTextColor)),
                    subtitle: Text('Hapus seluruh snapshot data cuaca lokal tersimpan', style: AppTypography.caption(secondaryTextColor)),
                    trailing: const Icon(Icons.delete_sweep_rounded, color: AppColors.warning),
                    onTap: () async {
                      await ref.read(weatherRepositoryProvider).clearCache();
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Cache cuaca lokal berhasil dibersihkan!'),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      }
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Section: Info Aplikasi
            _buildSectionHeader('TENTANG APLIKASI', secondaryTextColor),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: surfaceColor,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: elevatedColor, width: 1),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.accent.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.cloud_rounded, color: AppColors.accent, size: 24),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('ATMOS Weather', style: AppTypography.cardHeading(primaryTextColor)),
                          Text('Smart Weather Companion v1.0.0', style: AppTypography.caption(secondaryTextColor)),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Ditenagai oleh Open-Meteo Public API tanpa API key. Menggunakan Clean Architecture, Riverpod, dan Material 3.',
                    style: AppTypography.body(secondaryTextColor),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Text(
        title,
        style: TextStyle(
          fontFamily: AppTypography.fontFamily,
          fontSize: 12,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.0,
          color: color,
        ),
      ),
    );
  }
}
