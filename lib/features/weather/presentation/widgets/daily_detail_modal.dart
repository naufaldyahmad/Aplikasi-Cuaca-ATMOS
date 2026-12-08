import 'package:flutter/material.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/unit_converter.dart';
import '../../../../core/utils/weather_code_mapper.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_typography.dart';
import '../../domain/entities/daily_forecast.dart';

/// Modal bottom sheet displaying detailed metrics for a specific forecast day
class DailyDetailModal extends StatelessWidget {
  final DailyForecast day;
  final TemperatureUnit unit;

  const DailyDetailModal({
    super.key,
    required this.day,
    required this.unit,
  });

  static void show(BuildContext context, DailyForecast day, TemperatureUnit unit) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => DailyDetailModal(day: day, unit: unit),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryTextColor = isDark ? AppColors.darkPrimaryText : AppColors.lightPrimaryText;
    final secondaryTextColor = isDark ? AppColors.darkSecondaryText : AppColors.lightSecondaryText;
    final surfaceColor = isDark ? AppColors.darkPrimarySurface : AppColors.lightPrimarySurface;
    final cardBorderColor = isDark ? AppColors.darkElevatedSurface : AppColors.lightElevatedSurface;

    final condition = WeatherCodeMapper.getCondition(day.weatherCode);

    return Container(
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        border: Border.all(color: cardBorderColor, width: 1),
      ),
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Drag handle
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: cardBorderColor,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    DateFormatter.formatFullDate(day.date),
                    style: AppTypography.sectionHeading(primaryTextColor),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    condition.label,
                    style: AppTypography.body(secondaryTextColor),
                  ),
                ],
              ),
              Icon(condition.icon, size: 40, color: AppColors.accent),
            ],
          ),

          const SizedBox(height: 24),

          // Detail cards grid
          Row(
            children: [
              Expanded(
                child: _MetricTile(
                  icon: Icons.thermostat_rounded,
                  label: 'Suhu Tertinggi',
                  value: UnitConverter.formatTemperature(day.maxTemperature, unit),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _MetricTile(
                  icon: Icons.ac_unit_rounded,
                  label: 'Suhu Terendah',
                  value: UnitConverter.formatTemperature(day.minTemperature, unit),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _MetricTile(
                  icon: Icons.water_drop_rounded,
                  label: 'Peluang Hujan',
                  value: '${day.precipitationProbabilityMax}%',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _MetricTile(
                  icon: Icons.umbrella_rounded,
                  label: 'Curah Hujan',
                  value: '${day.precipitationSum.toStringAsFixed(1)} mm',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _MetricTile(
                  icon: Icons.wb_sunny_rounded,
                  label: 'Indeks UV Maksimal',
                  value: day.uvIndexMax.toStringAsFixed(1),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _MetricTile(
                  icon: Icons.wb_twilight_rounded,
                  label: 'Terbit / Terbenam',
                  value: '${DateFormatter.formatIsoHour(day.sunrise)} / ${DateFormatter.formatIsoHour(day.sunset)}',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _MetricTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryTextColor = isDark ? AppColors.darkPrimaryText : AppColors.lightPrimaryText;
    final secondaryTextColor = isDark ? AppColors.darkSecondaryText : AppColors.lightSecondaryText;
    final elevatedColor = isDark ? AppColors.darkElevatedSurface : AppColors.lightElevatedSurface;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: elevatedColor.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 14, color: AppColors.accent),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  style: AppTypography.micro(secondaryTextColor),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: AppTypography.cardHeading(primaryTextColor),
          ),
        ],
      ),
    );
  }
}
