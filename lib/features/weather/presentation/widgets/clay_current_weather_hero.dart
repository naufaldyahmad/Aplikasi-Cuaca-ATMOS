import 'package:flutter/material.dart';
import '../../../../core/utils/unit_converter.dart';
import '../../../../core/utils/weather_code_mapper.dart';
import '../../domain/entities/current_weather.dart';
import '../../domain/entities/daily_forecast.dart';
import '../../domain/entities/weather_location.dart';
import 'clay_weather_visualizer.dart';

/// Hero weather section matching the reference design:
/// - Top Bar with location & hamburger menu
/// - 3D Claymorphic cloud/sun/rain visualizer
/// - Large clean white temperature typography
/// - 3-dot pagination indicator
class ClayCurrentWeatherHero extends StatelessWidget {
  final WeatherLocation location;
  final CurrentWeather current;
  final DailyForecast? todayForecast;
  final TemperatureUnit unit;
  final bool isFromCache;
  final bool isFavorite;
  final VoidCallback onFavoriteTap;
  final VoidCallback onMenuTap;
  final VoidCallback onLocationTap;

  const ClayCurrentWeatherHero({
    super.key,
    required this.location,
    required this.current,
    this.todayForecast,
    required this.unit,
    this.isFromCache = false,
    required this.isFavorite,
    required this.onFavoriteTap,
    required this.onMenuTap,
    required this.onLocationTap,
  });

  @override
  Widget build(BuildContext context) {
    final condition = WeatherCodeMapper.getCondition(
      current.weatherCode,
      isDay: current.isDay,
    );

    return Column(
      children: [
        // Top App Bar: [Location + Star] on left, [Hamburger Menu] on right
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Location & Favorite
              InkWell(
                onTap: onLocationTap,
                borderRadius: BorderRadius.circular(16),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: Icon(
                          isFavorite ? Icons.star_rounded : Icons.star_border_rounded,
                          color: isFavorite ? const Color(0xFFFFD54F) : Colors.white.withValues(alpha: 0.9),
                          size: 24,
                        ),
                        onPressed: onFavoriteTap,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        tooltip: isFavorite ? 'Hapus dari favorit' : 'Simpan kota',
                      ),
                      const SizedBox(width: 8),
                      const Icon(
                        Icons.location_on_outlined,
                        color: Colors.white,
                        size: 20,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        location.name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                          letterSpacing: 0.2,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: Colors.white.withValues(alpha: 0.8),
                        size: 18,
                      ),
                    ],
                  ),
                ),
              ),

              // Hamburger menu button
              IconButton(
                icon: const Icon(Icons.menu_rounded, color: Colors.white, size: 26),
                onPressed: onMenuTap,
                padding: const EdgeInsets.all(4),
                constraints: const BoxConstraints(),
                tooltip: 'Menu Navigasi',
              ),
            ],
          ),
        ),

        if (isFromCache)
          Container(
            margin: const EdgeInsets.only(top: 4, bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.offline_bolt_rounded, size: 14, color: Colors.white),
                SizedBox(width: 6),
                Text(
                  'Data Tersimpan (Offline)',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),

        const SizedBox(height: 12),

        // 3D Claymorphic Weather Visualizer
        ClayWeatherVisualizer(
          weatherCode: current.weatherCode,
          isDay: current.isDay,
          size: 210,
        ),

        const SizedBox(height: 16),

        // Large Temperature Typography (matching 29° in reference)
        Text(
          UnitConverter.formatTemperature(current.temperature, unit),
          style: const TextStyle(
            fontSize: 82,
            fontWeight: FontWeight.w200,
            letterSpacing: -3.0,
            color: Colors.white,
            height: 1.0,
            shadows: [
              Shadow(
                color: Color(0x1A000000),
                offset: Offset(0, 4),
                blurRadius: 10,
              ),
            ],
          ),
        ),

        const SizedBox(height: 4),

        // Condition label + feels like / high & low
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              condition.label,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: Colors.white.withValues(alpha: 0.95),
              ),
            ),
            if (todayForecast != null) ...[
              Text(
                '  •  ',
                style: TextStyle(color: Colors.white.withValues(alpha: 0.6)),
              ),
              Text(
                'T: ${UnitConverter.formatTemperature(todayForecast!.maxTemperature, unit)}  R: ${UnitConverter.formatTemperature(todayForecast!.minTemperature, unit)}',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: Colors.white.withValues(alpha: 0.9),
                ),
              ),
            ],
          ],
        ),

        const SizedBox(height: 16),

        // 3-Dot Pagination indicator (from reference image)
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 5,
              height: 5,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.4),
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
            Container(
              width: 16,
              height: 5,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.9),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            const SizedBox(width: 6),
            Container(
              width: 5,
              height: 5,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.4),
                shape: BoxShape.circle,
              ),
            ),
          ],
        ),

        const SizedBox(height: 20),
      ],
    );
  }
}
