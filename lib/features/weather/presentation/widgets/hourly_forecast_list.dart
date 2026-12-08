import 'package:flutter/material.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/unit_converter.dart';
import '../../../../core/utils/weather_code_mapper.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_typography.dart';
import '../../domain/entities/hourly_forecast.dart';

/// Horizontally scrollable hourly forecast list highlighting the current hour
class HourlyForecastList extends StatelessWidget {
  final List<HourlyForecast> hourlyList;
  final TemperatureUnit unit;

  const HourlyForecastList({
    super.key,
    required this.hourlyList,
    required this.unit,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryTextColor = isDark ? AppColors.darkPrimaryText : AppColors.lightPrimaryText;
    final secondaryTextColor = isDark ? AppColors.darkSecondaryText : AppColors.lightSecondaryText;
    final surfaceColor = isDark ? AppColors.darkPrimarySurface : AppColors.lightPrimarySurface;
    final cardBorderColor = isDark ? AppColors.darkElevatedSurface : AppColors.lightElevatedSurface;

    final now = DateTime.now();
    // Filter to start from current hour and take next 24 hours
    final upcomingHours = hourlyList.where((h) {
      return h.time.isAfter(now.subtract(const Duration(minutes: 50)));
    }).take(24).toList();

    final displayList = upcomingHours.isNotEmpty ? upcomingHours : hourlyList.take(24).toList();

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: cardBorderColor, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                const Icon(Icons.access_time_rounded, size: 16, color: AppColors.accent),
                const SizedBox(width: 8),
                Text(
                  'PRAKIRAAN PER JAM',
                  style: AppTypography.cardHeading(secondaryTextColor),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 118,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: displayList.length,
              separatorBuilder: (context, index) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final item = displayList[index];
                final isCurrentHour = index == 0;
                final condition = WeatherCodeMapper.getCondition(
                  item.weatherCode,
                  isDay: item.time.hour >= 6 && item.time.hour < 18,
                );

                return Container(
                  width: 68,
                  padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
                  decoration: BoxDecoration(
                    color: isCurrentHour
                        ? AppColors.accent.withValues(alpha: 0.15)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(18),
                    border: isCurrentHour
                        ? Border.all(color: AppColors.accent.withValues(alpha: 0.4), width: 1)
                        : null,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        isCurrentHour ? 'Sekarang' : DateFormatter.formatHour(item.time),
                        style: TextStyle(
                          fontFamily: AppTypography.fontFamily,
                          fontSize: 12,
                          fontWeight: isCurrentHour ? FontWeight.w700 : FontWeight.w500,
                          color: isCurrentHour ? AppColors.accent : secondaryTextColor,
                        ),
                      ),
                      Icon(
                        condition.icon,
                        size: 24,
                        color: isCurrentHour ? AppColors.accent : secondaryTextColor,
                      ),
                      if (item.precipitationProbability > 0)
                        Text(
                          '${item.precipitationProbability}%',
                          style: AppTypography.micro(AppColors.rainTint),
                        )
                      else
                        const SizedBox(height: 12),
                      Text(
                        UnitConverter.formatTemperature(item.temperature, unit),
                        style: AppTypography.cardHeading(primaryTextColor),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
