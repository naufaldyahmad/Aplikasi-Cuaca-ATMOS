import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_typography.dart';
import '../../domain/entities/hourly_forecast.dart';

/// Hourly rain probability bar chart
class RainProbabilityChart extends StatelessWidget {
  final List<HourlyForecast> hourlyList;
  final int hourCount;

  const RainProbabilityChart({
    super.key,
    required this.hourlyList,
    required this.hourCount,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final secondaryTextColor = isDark ? AppColors.darkSecondaryText : AppColors.lightSecondaryText;
    final cardBorderColor = isDark ? AppColors.darkElevatedSurface : AppColors.lightElevatedSurface;

    final displayHours = hourlyList.take(hourCount).toList();
    if (displayHours.isEmpty) return const SizedBox.shrink();

    final barGroups = <BarChartGroupData>[];
    for (var i = 0; i < displayHours.length; i++) {
      final prob = displayHours[i].precipitationProbability.toDouble();
      barGroups.add(
        BarChartGroupData(
          x: i,
          barRods: [
            BarChartRodData(
              toY: prob,
              color: prob > 40 ? AppColors.rainTint : AppColors.rainTint.withValues(alpha: 0.4),
              width: hourCount > 24 ? 4 : 8,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
            ),
          ],
        ),
      );
    }

    return SizedBox(
      height: 140,
      child: BarChart(
        BarChartData(
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: 25,
            getDrawingHorizontalLine: (value) => FlLine(
              color: cardBorderColor.withValues(alpha: 0.4),
              strokeWidth: 1,
              dashArray: [4, 4],
            ),
          ),
          titlesData: FlTitlesData(
            leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 24,
                interval: hourCount > 24 ? 8 : 4,
                getTitlesWidget: (value, meta) {
                  final index = value.toInt();
                  if (index >= 0 && index < displayHours.length) {
                    return Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        DateFormatter.formatHour(displayHours[index].time),
                        style: AppTypography.micro(secondaryTextColor),
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
          ),
          borderData: FlBorderData(show: false),
          minY: 0,
          maxY: 100,
          barGroups: barGroups,
        ),
      ),
    );
  }
}
