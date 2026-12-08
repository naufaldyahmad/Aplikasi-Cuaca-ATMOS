import 'package:flutter/material.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/weather_code_mapper.dart';
import '../../../../theme/weather_theme_palette.dart';
import '../../domain/entities/daily_forecast.dart';

/// 5-Day horizontal forecast pill row directly matching the reference design:
/// - Active day (Today) has vibrant theme colored pill with white icon & text
/// - Inactive days have soft white/light pill with dark text
/// - Day labels ("Hari Ini", "Besok", "Lusa", etc.) positioned below
class ClayDailyForecastPills extends StatefulWidget {
  final List<DailyForecast> dailyList;
  final WeatherThemePalette palette;
  final ValueChanged<DailyForecast>? onDayTap;

  const ClayDailyForecastPills({
    super.key,
    required this.dailyList,
    required this.palette,
    this.onDayTap,
  });

  @override
  State<ClayDailyForecastPills> createState() => _ClayDailyForecastPillsState();
}

class _ClayDailyForecastPillsState extends State<ClayDailyForecastPills> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    if (widget.dailyList.isEmpty) return const SizedBox.shrink();

    final displayList = widget.dailyList.take(5).toList();

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      decoration: BoxDecoration(
        color: widget.palette.cardBackground,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: widget.palette.cardShadowColor,
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List.generate(displayList.length, (index) {
          final day = displayList[index];
          final isSelected = index == _selectedIndex;
          final condition = WeatherCodeMapper.getCondition(day.weatherCode);

          String dayLabel;
          if (index == 0) {
            dayLabel = 'Hari Ini';
          } else if (index == 1) {
            dayLabel = 'Besok';
          } else if (index == 2) {
            dayLabel = 'Lusa';
          } else {
            dayLabel = DateFormatter.formatShortDay(day.date);
          }

          final maxTemp = day.maxTemperature.round();
          final minTemp = day.minTemperature.round();

          return InkWell(
            onTap: () {
              setState(() {
                _selectedIndex = index;
              });
              if (widget.onDayTap != null) {
                widget.onDayTap!(day);
              }
            },
            borderRadius: BorderRadius.circular(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Rounded Pill Container
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 58,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? widget.palette.pillActiveBackground
                        : widget.palette.pillInactiveBackground,
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: widget.palette.pillActiveBackground.withValues(alpha: 0.35),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ]
                        : null,
                  ),
                  child: Column(
                    children: [
                      // Weather Icon
                      Icon(
                        condition.icon,
                        size: 22,
                        color: isSelected ? Colors.white : const Color(0xFF8C98A8),
                      ),
                      const SizedBox(height: 8),
                      // Temperature Range (e.g. 31/20)
                      Text(
                        '$maxTemp/$minTemp',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: isSelected ? Colors.white : widget.palette.textPrimaryOnCard,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 8),

                // Day Label below
                Text(
                  dayLabel,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected ? widget.palette.primaryAccent : widget.palette.textSecondaryOnCard,
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}
