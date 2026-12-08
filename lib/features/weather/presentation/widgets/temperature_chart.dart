import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/unit_converter.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_typography.dart';
import '../../domain/entities/hourly_forecast.dart';

/// Interactive FlChart temperature and precipitation visualizer
class TemperatureChart extends StatefulWidget {
  final List<HourlyForecast> hourlyList;
  final TemperatureUnit unit;
  final int hourCount;

  const TemperatureChart({
    super.key,
    required this.hourlyList,
    required this.unit,
    required this.hourCount,
  });

  @override
  State<TemperatureChart> createState() => _TemperatureChartState();
}

class _TemperatureChartState extends State<TemperatureChart> {
  int? touchedIndex;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryTextColor = isDark ? AppColors.darkPrimaryText : AppColors.lightPrimaryText;
    final secondaryTextColor = isDark ? AppColors.darkSecondaryText : AppColors.lightSecondaryText;
    final cardBorderColor = isDark ? AppColors.darkElevatedSurface : AppColors.lightElevatedSurface;

    final displayHours = widget.hourlyList.take(widget.hourCount).toList();
    if (displayHours.isEmpty) {
      return const SizedBox(
        height: 180,
        child: Center(child: Text('Data tidak cukup untuk grafik')),
      );
    }

    final spots = <FlSpot>[];
    double minTemp = displayHours.first.temperature;
    double maxTemp = displayHours.first.temperature;

    for (var i = 0; i < displayHours.length; i++) {
      final t = displayHours[i].temperature;
      if (t < minTemp) minTemp = t;
      if (t > maxTemp) maxTemp = t;
      spots.add(FlSpot(i.toDouble(), t));
    }

    final tempInterval = ((maxTemp - minTemp) / 4).clamp(1.0, 10.0);

    return Column(
      children: [
        SizedBox(
          height: 180,
          child: LineChart(
            LineChartData(
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                horizontalInterval: tempInterval,
                getDrawingHorizontalLine: (value) => FlLine(
                  color: cardBorderColor.withValues(alpha: 0.5),
                  strokeWidth: 1,
                  dashArray: [4, 4],
                ),
              ),
              titlesData: FlTitlesData(
                rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 28,
                    interval: widget.hourCount > 24 ? 8 : 4,
                    getTitlesWidget: (value, meta) {
                      final index = value.toInt();
                      if (index >= 0 && index < displayHours.length) {
                        return Padding(
                          padding: const EdgeInsets.only(top: 8),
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
              minX: 0,
              maxX: (displayHours.length - 1).toDouble(),
              minY: minTemp - 2,
              maxY: maxTemp + 2,
              lineTouchData: LineTouchData(
                enabled: true,
                touchCallback: (FlTouchEvent event, LineTouchResponse? touchResponse) {
                  setState(() {
                    if (event is FlTapUpEvent || event is FlPanUpdateEvent) {
                      final spotIndex = touchResponse?.lineBarSpots?.first.spotIndex;
                      touchedIndex = spotIndex;
                    }
                  });
                },
                touchTooltipData: LineTouchTooltipData(
                  getTooltipColor: (_) => AppColors.darkElevatedSurface,
                  getTooltipItems: (touchedSpots) {
                    return touchedSpots.map((spot) {
                      final hourData = displayHours[spot.spotIndex];
                      final timeStr = DateFormatter.formatHour(hourData.time);
                      final tempStr = UnitConverter.formatTemperature(spot.y, widget.unit);
                      return LineTooltipItem(
                        '$timeStr\n$tempStr',
                        const TextStyle(
                          color: AppColors.accent,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      );
                    }).toList();
                  },
                ),
              ),
              lineBarsData: [
                LineChartBarData(
                  spots: spots,
                  isCurved: true,
                  curveSmoothness: 0.35,
                  color: AppColors.accent,
                  barWidth: 3,
                  isStrokeCapRound: true,
                  dotData: FlDotData(
                    show: true,
                    checkToShowDot: (spot, barData) {
                      return spot.x.toInt() % 4 == 0 || spot.x.toInt() == touchedIndex;
                    },
                    getDotPainter: (spot, percent, barData, index) {
                      final isSelected = spot.x.toInt() == touchedIndex;
                      return FlDotCirclePainter(
                        radius: isSelected ? 6 : 3,
                        color: isSelected ? AppColors.sunnyTint : AppColors.accent,
                        strokeWidth: 2,
                        strokeColor: AppColors.darkPrimarySurface,
                      );
                    },
                  ),
                  belowBarData: BarAreaData(
                    show: true,
                    gradient: LinearGradient(
                      colors: [
                        AppColors.accent.withValues(alpha: 0.25),
                        AppColors.accent.withValues(alpha: 0.0),
                      ],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        // Touched details preview
        if (touchedIndex != null && touchedIndex! < displayHours.length) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: cardBorderColor.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Pukul ${DateFormatter.formatHour(displayHours[touchedIndex!].time)}: ',
                  style: AppTypography.caption(secondaryTextColor),
                ),
                Text(
                  UnitConverter.formatTemperature(displayHours[touchedIndex!].temperature, widget.unit),
                  style: AppTypography.cardHeading(primaryTextColor),
                ),
                Text(
                  ' • Hujan: ${displayHours[touchedIndex!].precipitationProbability}%',
                  style: AppTypography.caption(AppColors.rainTint),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
