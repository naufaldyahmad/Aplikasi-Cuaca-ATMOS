import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/utils/unit_converter.dart';
import '../../../../core/utils/weather_code_mapper.dart';
import '../../../../theme/weather_theme_palette.dart';
import '../../../settings/presentation/providers/settings_provider.dart';
import '../providers/weather_provider.dart';
import 'location_search_screen.dart';

/// Screen displaying user's saved favorite locations.
/// Background gradient is provided by the parent MainNavigationShell.
class SavedLocationsScreen extends ConsumerWidget {
  const SavedLocationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favorites = ref.watch(favoritesNotifierProvider);
    final weatherState = ref.watch(weatherNotifierProvider);
    final settings = ref.watch(settingsProvider);

    final currentCode = weatherState.weatherData?.current.weatherCode ?? 0;
    final isDay = weatherState.weatherData?.current.isDay ?? true;
    final palette =
        WeatherThemePalette.fromWeatherCode(currentCode, isDay: isDay);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: favorites.isEmpty
          ? Center(child: _buildEmptyState(palette, context))
          : Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
                  itemCount: favorites.length,
                  separatorBuilder: (_, i) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final loc = favorites[index];
                    final isCurrentSelected =
                        (weatherState.selectedLocation.latitude - loc.latitude)
                                    .abs() <
                                0.01 &&
                            (weatherState.selectedLocation.longitude -
                                        loc.longitude)
                                    .abs() <
                                0.01;

                    return _buildLocationCard(
                      context: context,
                      ref: ref,
                      loc: loc,
                      isCurrentSelected: isCurrentSelected,
                      weatherState: weatherState,
                      settings: settings,
                      palette: palette,
                    );
                  },
                ),
              ),
            ),
    );
  }

  Widget _buildEmptyState(WeatherThemePalette palette, BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 32),
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: palette.cardBackground,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: palette.cardShadowColor,
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: palette.iconCircleTint,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.bookmark_border_rounded,
              size: 36,
              color: palette.primaryAccent,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Belum Ada Lokasi Disimpan',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: palette.textPrimaryOnCard,
              letterSpacing: -0.2,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Tekan bintang pada halaman utama atau tambahkan kota baru.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: palette.textSecondaryOnCard,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 20),
          // Add location CTA button
          GestureDetector(
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                    builder: (_) => const LocationSearchScreen()),
              );
            },
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              decoration: BoxDecoration(
                color: palette.primaryAccent,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: palette.primaryAccent.withValues(alpha: 0.35),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.add_location_alt_rounded,
                      color: Colors.white, size: 18),
                  const SizedBox(width: 8),
                  const Text(
                    'Tambah Lokasi',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLocationCard({
    required BuildContext context,
    required WidgetRef ref,
    required dynamic loc,
    required bool isCurrentSelected,
    required dynamic weatherState,
    required dynamic settings,
    required WeatherThemePalette palette,
  }) {
    final condition = weatherState.weatherData != null && isCurrentSelected
        ? WeatherCodeMapper.getCondition(
            weatherState.weatherData!.current.weatherCode)
        : null;

    return Dismissible(
      key: Key('fav_${loc.id}_${loc.latitude}'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              const Color(0xFFFF5F6D).withValues(alpha: 0.0),
              const Color(0xFFFF5F6D),
            ],
          ),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.25),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.delete_outline_rounded,
              color: Colors.white, size: 22),
        ),
      ),
      onDismissed: (_) {
        ref.read(favoritesNotifierProvider.notifier).removeFavorite(loc);
      },
      child: GestureDetector(
        onTap: () {
          ref.read(weatherNotifierProvider.notifier).loadWeather(
                location: loc,
                forceRefresh: false,
              );
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Menampilkan cuaca ${loc.name}'),
              duration: const Duration(seconds: 1),
              behavior: SnackBarBehavior.floating,
              backgroundColor: palette.primaryAccent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          );
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: palette.cardBackground,
            borderRadius: BorderRadius.circular(24),
            border: isCurrentSelected
                ? Border.all(
                    color: palette.primaryAccent.withValues(alpha: 0.5),
                    width: 1.5,
                  )
                : null,
            boxShadow: [
              BoxShadow(
                color: isCurrentSelected
                    ? palette.primaryAccent.withValues(alpha: 0.18)
                    : palette.cardShadowColor,
                blurRadius: isCurrentSelected ? 20 : 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            children: [
              // Icon circle
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isCurrentSelected
                      ? palette.primaryAccent
                      : palette.iconCircleTint,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: isCurrentSelected
                      ? [
                          BoxShadow(
                            color:
                                palette.primaryAccent.withValues(alpha: 0.35),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          )
                        ]
                      : null,
                ),
                child: Icon(
                  condition?.icon ?? Icons.location_city_rounded,
                  size: 22,
                  color:
                      isCurrentSelected ? Colors.white : palette.primaryAccent,
                ),
              ),
              const SizedBox(width: 14),

              // City info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      loc.name,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: palette.textPrimaryOnCard,
                        letterSpacing: -0.2,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      loc.displayName,
                      style: TextStyle(
                        fontSize: 12,
                        color: palette.textSecondaryOnCard,
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),

              // Trailing — temperature + badge if active, else arrow
              if (isCurrentSelected && weatherState.weatherData != null)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      UnitConverter.formatTemperature(
                        weatherState.weatherData!.current.temperature,
                        settings.temperatureUnit,
                      ),
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: palette.primaryAccent,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: palette.pillActiveBackground,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'Aktif',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                )
              else
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: palette.pillInactiveBackground,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 14,
                    color: palette.textSecondaryOnCard,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
