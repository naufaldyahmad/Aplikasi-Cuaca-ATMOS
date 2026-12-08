import 'package:flutter/material.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/unit_converter.dart';
import '../../../../core/utils/weather_code_mapper.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_typography.dart';
import '../../domain/entities/daily_forecast.dart';

/// 7-day forecast list with temperature min/max range visualizer
class DailyForecastCard extends StatelessWidget {
  final List<DailyForecast> dailyList;
  final TemperatureUnit unit;
  final ValueChanged<DailyForecast>? onDayTap;

  const DailyForecastCard({
    super.key,
    required this.dailyList,
    required this.unit,
    this.onDayTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryTextColor = isDark ? AppColors.darkPrimaryText : AppColors.lightPrimaryText;
    final secondaryTextColor = isDark ? AppColors.darkSecondaryText : AppColors.lightSecondaryText;
    final surfaceColor = isDark ? AppColors.darkPrimarySurface : AppColors.lightPrimarySurface;
    final cardBorderColor = isDark ? AppColors.darkElevatedSurface : AppColors.lightElevatedSurface;

    if (dailyList.isEmpty) return const SizedBox.shrink();

    // Determine overall min & max across the week for relative temperature bar normalization
    final overallMin = dailyList.fold<double>(
      dailyList.first.minTemperature,
      (min, d) => d.minTemperature < min ? d.minTemperature : min,
    );
    final overallMax = dailyList.fold<double>(
      dailyList.first.maxTemperature,
      (max, d) => d.maxTemperature > max ? d.maxTemperature : max,
    );
    final tempRange = (overallMax - overallMin).clamp(1.0, 50.0);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: cardBorderColor, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.calendar_month_rounded, size: 16, color: AppColors.accent),
              const SizedBox(width: 8),
              Text(
                'PRAKIRAAN 7 HARI',
                style: AppTypography.cardHeading(secondaryTextColor),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: dailyList.length,
            separatorBuilder: (context, index) => Divider(
              color: cardBorderColor,
              height: 20,
            ),
            itemBuilder: (context, index) {
              final day = dailyList[index];
              final isToday = index == 0;
              final condition = WeatherCodeMapper.getCondition(day.weatherCode);

              // Calculate bar relative offsets
              final leftFraction = ((day.minTemperature - overallMin) / tempRange).clamp(0.0, 1.0);
              final rightFraction = ((day.maxTemperature - overallMin) / tempRange).clamp(0.0, 1.0);

              return InkWell(
                onTap: onDayTap != null ? () => onDayTap!(day) : null,
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      // Day label
                      SizedBox(
                        width: 72,
                        child: Text(
                          isToday ? 'Hari ini' : DateFormatter.formatShortDay(day.date),
                          style: TextStyle(
                            fontFamily: AppTypography.fontFamily,
                            fontSize: 14,
                            fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
                            color: isToday ? AppColors.accent : primaryTextColor,
                          ),
                        ),
                      ),

                      // Icon & rain chance
                      SizedBox(
                        width: 50,
                        child: Row(
                          children: [
                            Icon(condition.icon, size: 20, color: AppColors.accent),
                            const SizedBox(width: 4),
                            if (day.precipitationProbabilityMax > 20)
                              Text(
                                '${day.precipitationProbabilityMax}%',
                                style: AppTypography.micro(AppColors.rainTint),
                              ),
                          ],
                        ),
                      ),

                      const SizedBox(width: 8),

                      // Min temp text
                      SizedBox(
                        width: 32,
                        child: Text(
                          UnitConverter.formatTemperature(day.minTemperature, unit),
                          style: AppTypography.caption(secondaryTextColor),
                          textAlign: TextAlign.right,
                        ),
                      ),

                      const SizedBox(width: 8),

                      // Relative gradient temperature bar
                      Expanded(
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final width = constraints.maxWidth;
                            final barLeft = width * leftFraction;
                            final barWidth = (width * (rightFraction - leftFraction)).clamp(12.0, width);

                            return Stack(
                              alignment: Alignment.centerLeft,
                              children: [
                                Container(
                                  height: 4,
                                  decoration: BoxDecoration(
                                    color: cardBorderColor,
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                ),
                                Positioned(
                                  left: barLeft,
                                  width: barWidth,
                                  child: Container(
                                    height: 4,
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                        colors: [AppColors.accent, AppColors.sunnyTint],
                                      ),
                                      borderRadius: BorderRadius.circular(2),
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),

                      const SizedBox(width: 8),

                      // Max temp text
                      SizedBox(
                        width: 32,
                        child: Text(
                          UnitConverter.formatTemperature(day.maxTemperature, unit),
                          style: AppTypography.cardHeading(primaryTextColor),
                          textAlign: TextAlign.left,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
