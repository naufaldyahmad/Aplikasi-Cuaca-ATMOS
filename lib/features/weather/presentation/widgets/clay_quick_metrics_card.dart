import 'package:flutter/material.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/unit_converter.dart';
import '../../../../theme/weather_theme_palette.dart';
import '../../domain/entities/current_weather.dart';
import '../../domain/entities/daily_forecast.dart';

/// Floating white pill card showing 3 quick metrics:
/// - Humidity (Kelembaban)
/// - Wind Speed (Kecepatan Angin)
/// - Sunrise (Matahari Terbit)
class ClayQuickMetricsCard extends StatelessWidget {
  final CurrentWeather current;
  final DailyForecast? todayDaily;
  final WindSpeedUnit windUnit;
  final WeatherThemePalette palette;

  const ClayQuickMetricsCard({
    super.key,
    required this.current,
    this.todayDaily,
    required this.windUnit,
    required this.palette,
  });

  @override
  Widget build(BuildContext context) {
    final sunriseTime = todayDaily != null && todayDaily!.sunrise.isNotEmpty
        ? DateFormatter.formatIsoHour(todayDaily!.sunrise)
        : '05:30';

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      decoration: BoxDecoration(
        color: palette.cardBackground,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: palette.cardShadowColor,
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          // 1. Humidity
          _buildMetricItem(
            icon: Icons.water_drop_rounded,
            iconTint: palette.primaryAccent,
            circleBg: palette.iconCircleTint,
            label: 'Kelembaban',
            value: '${current.relativeHumidity}%',
          ),

          // Divider
          Container(
            width: 1,
            height: 38,
            color: const Color(0xFFF0F3F7),
          ),

          // 2. Wind speed
          _buildMetricItem(
            icon: Icons.air_rounded,
            iconTint: palette.primaryAccent,
            circleBg: palette.iconCircleTint,
            label: 'Kecepatan',
            value: UnitConverter.formatWindSpeed(current.windSpeed, windUnit),
          ),

          // Divider
          Container(
            width: 1,
            height: 38,
            color: const Color(0xFFF0F3F7),
          ),

          // 3. Sunrise
          _buildMetricItem(
            icon: Icons.wb_twilight_rounded,
            iconTint: palette.primaryAccent,
            circleBg: palette.iconCircleTint,
            label: 'Terbit',
            value: sunriseTime,
          ),
        ],
      ),
    );
  }

  Widget _buildMetricItem({
    required IconData icon,
    required Color iconTint,
    required Color circleBg,
    required String label,
    required String value,
  }) {
    return Expanded(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: circleBg,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 20, color: iconTint),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                  color: palette.textSecondaryOnCard,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: palette.textPrimaryOnCard,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
