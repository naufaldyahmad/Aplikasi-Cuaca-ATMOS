import 'package:flutter/material.dart';
import '../../../../core/utils/unit_converter.dart';
import '../../../../core/utils/weather_code_mapper.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_typography.dart';
import '../../domain/entities/current_weather.dart';
import '../../domain/entities/daily_forecast.dart';
import '../../domain/entities/weather_location.dart';

/// Hero weather component with large typography and dynamic condition styling
class CurrentWeatherHero extends StatelessWidget {
  final WeatherLocation location;
  final CurrentWeather current;
  final DailyForecast? todayForecast;
  final TemperatureUnit unit;
  final bool isFromCache;
  final VoidCallback? onFavoriteTap;
  final bool isFavorite;

  const CurrentWeatherHero({
    super.key,
    required this.location,
    required this.current,
    this.todayForecast,
    required this.unit,
    this.isFromCache = false,
    this.onFavoriteTap,
    this.isFavorite = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryTextColor = isDark ? AppColors.darkPrimaryText : AppColors.lightPrimaryText;
    final secondaryTextColor = isDark ? AppColors.darkSecondaryText : AppColors.lightSecondaryText;
    final mutedTextColor = isDark ? AppColors.darkMutedText : AppColors.lightMutedText;

    final condition = WeatherCodeMapper.getCondition(
      current.weatherCode,
      isDay: current.isDay,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (isFromCache)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.warning.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.cloud_sync_outlined, size: 14, color: AppColors.warning),
                const SizedBox(width: 6),
                Text(
                  'Data Tersimpan (Offline Mode)',
                  style: AppTypography.micro(AppColors.warning),
                ),
              ],
            ),
          ),

        // City & Favorite Icon
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (location.isCurrentLocation)
              const Padding(
                padding: EdgeInsets.only(right: 6),
                child: Icon(Icons.near_me_rounded, size: 18, color: AppColors.accent),
              ),
            Flexible(
              child: Text(
                location.name.toUpperCase(),
                style: TextStyle(
                  fontFamily: AppTypography.fontFamily,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 2.0,
                  color: secondaryTextColor,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (onFavoriteTap != null)
              IconButton(
                icon: Icon(
                  isFavorite ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                  color: isFavorite ? AppColors.accent : mutedTextColor,
                  size: 20,
                ),
                onPressed: onFavoriteTap,
                padding: const EdgeInsets.all(4),
                constraints: const BoxConstraints(),
              ),
          ],
        ),

        const SizedBox(height: 6),

        // Hero Temperature
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              UnitConverter.formatTemperature(current.temperature, unit),
              style: AppTypography.heroTemperature(primaryTextColor),
            ),
          ],
        ),

        const SizedBox(height: 4),

        // Condition description & icon
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(condition.icon, size: 20, color: AppColors.accent),
            const SizedBox(width: 8),
            Text(
              condition.label,
              style: AppTypography.sectionHeading(primaryTextColor),
            ),
          ],
        ),

        const SizedBox(height: 8),

        // Feels like + High / Low
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Terasa ${UnitConverter.formatTemperature(current.apparentTemperature, unit)}',
              style: AppTypography.body(secondaryTextColor),
            ),
            if (todayForecast != null) ...[
              Text(
                '  •  ',
                style: AppTypography.body(mutedTextColor),
              ),
              Text(
                'T: ${UnitConverter.formatTemperature(todayForecast!.maxTemperature, unit)}  R: ${UnitConverter.formatTemperature(todayForecast!.minTemperature, unit)}',
                style: AppTypography.body(secondaryTextColor),
              ),
            ],
          ],
        ),
      ],
    );
  }
}
