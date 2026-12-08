import 'package:flutter/material.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/unit_converter.dart';
import '../../../../theme/weather_theme_palette.dart';
import '../../domain/entities/hourly_forecast.dart';

/// Hourly forecast bar chart matching the bottom card in the reference image:
/// - Top row: Hours (e.g. 10:00, 11:00, Sekarang, 14:00, 15:00...)
/// - Middle: Vertical rounded capsules (bars) with gradient matching current theme
/// - Bottom row: Temperatures (e.g. 24°, 26°, 28°...)
class ClayHourlyForecastCard extends StatelessWidget {
  final List<HourlyForecast> hourlyList;
  final TemperatureUnit unit;
  final WeatherThemePalette palette;

  const ClayHourlyForecastCard({
    super.key,
    required this.hourlyList,
    required this.unit,
    required this.palette,
  });

  @override
  Widget build(BuildContext context) {
    if (hourlyList.isEmpty) return const SizedBox.shrink();

    final now = DateTime.now();
    // Filter to start around current hour and take 12 upcoming hours
    final upcoming = hourlyList.where((h) {
      return h.time.isAfter(now.subtract(const Duration(minutes: 50)));
    }).take(12).toList();

    final displayList = upcoming.isNotEmpty ? upcoming : hourlyList.take(12).toList();

    // Determine min and max temperature for normalizing bar heights
    final minTemp = displayList.fold<double>(
      displayList.first.temperature,
      (min, h) => h.temperature < min ? h.temperature : min,
    );
    final maxTemp = displayList.fold<double>(
      displayList.first.temperature,
      (max, h) => h.temperature > max ? h.temperature : max,
    );
    final tempDelta = (maxTemp - minTemp).clamp(2.0, 40.0);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.symmetric(vertical: 20),
      decoration: BoxDecoration(
        color: palette.cardBackground,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: palette.cardShadowColor,
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'PRAKIRAAN PER JAM',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                    color: palette.textSecondaryOnCard,
                  ),
                ),
                Icon(
                  Icons.bar_chart_rounded,
                  size: 16,
                  color: palette.primaryAccent,
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 140,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: displayList.length,
              separatorBuilder: (context, index) => const SizedBox(width: 16),
              itemBuilder: (context, index) {
                final item = displayList[index];
                final isCurrentHour = index == 0;

                // Normalize bar height between 24 and 64 px
                final fraction = ((item.temperature - minTemp) / tempDelta).clamp(0.0, 1.0);
                final barHeight = 24.0 + (fraction * 40.0);

                final hourLabel = isCurrentHour ? 'Sekarang' : DateFormatter.formatHour(item.time);

                return SizedBox(
                  width: 52,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Top Hour Label
                      Text(
                        hourLabel,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: isCurrentHour ? FontWeight.w700 : FontWeight.w500,
                          color: isCurrentHour ? palette.primaryAccent : palette.textSecondaryOnCard,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),

                      // Vertical Rounded Capsule Bar
                      Container(
                        height: 64,
                        alignment: Alignment.bottomCenter,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          width: 8,
                          height: barHeight,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: isCurrentHour
                                  ? [
                                      palette.primaryAccent,
                                      palette.secondaryAccent,
                                    ]
                                  : [
                                      palette.secondaryAccent.withValues(alpha: 0.6),
                                      palette.primaryAccent.withValues(alpha: 0.2),
                                    ],
                            ),
                            borderRadius: BorderRadius.circular(5),
                          ),
                        ),
                      ),

                      // Bottom Temperature Label
                      Text(
                        '${item.temperature.round()}°',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: isCurrentHour ? FontWeight.w700 : FontWeight.w600,
                          color: isCurrentHour ? palette.primaryAccent : palette.textPrimaryOnCard,
                        ),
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
