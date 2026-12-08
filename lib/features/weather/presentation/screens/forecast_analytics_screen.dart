import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../theme/weather_theme_palette.dart';
import '../../../settings/presentation/providers/settings_provider.dart';
import '../providers/weather_provider.dart';
import '../widgets/clay_daily_forecast_pills.dart';
import '../widgets/daily_detail_modal.dart';
import '../widgets/rain_probability_chart.dart';
import '../widgets/temperature_chart.dart';

/// Screen 2: Forecast Analytics — uses transparent background, gradient
/// is provided by the parent MainNavigationShell.
class ForecastAnalyticsScreen extends ConsumerStatefulWidget {
  const ForecastAnalyticsScreen({super.key});

  @override
  ConsumerState<ForecastAnalyticsScreen> createState() =>
      _ForecastAnalyticsScreenState();
}

class _ForecastAnalyticsScreenState
    extends ConsumerState<ForecastAnalyticsScreen> {
  int _selectedHours = 24;

  @override
  Widget build(BuildContext context) {
    final weatherState = ref.watch(weatherNotifierProvider);
    final settingsState = ref.watch(settingsProvider);

    final currentCode = weatherState.weatherData?.current.weatherCode ?? 0;
    final isDay = weatherState.weatherData?.current.isDay ?? true;
    final palette =
        WeatherThemePalette.fromWeatherCode(currentCode, isDay: isDay);

    final data = weatherState.weatherData;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: data == null
          ? Center(
              child: _buildEmptyState(palette),
            )
          : Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
                  children: [
                    // ── Period Selector ──
                    _buildPeriodSelectorCard(palette),

                    const SizedBox(height: 16),

                    // ── Temperature Chart ──
                    _buildChartCard(
                      palette: palette,
                      icon: Icons.show_chart_rounded,
                      title: 'TREN SUHU UDARA',
                      subtitle: 'Sentuh titik untuk melihat detail',
                      child: TemperatureChart(
                        hourlyList: data.hourly,
                        unit: settingsState.temperatureUnit,
                        hourCount: _selectedHours,
                      ),
                    ),

                    const SizedBox(height: 16),

                    // ── Rain Probability Chart ──
                    _buildChartCard(
                      palette: palette,
                      icon: Icons.water_drop_rounded,
                      iconColor: palette.secondaryAccent,
                      title: 'PELUANG CURAH HUJAN (%)',
                      child: RainProbabilityChart(
                        hourlyList: data.hourly,
                        hourCount: _selectedHours,
                      ),
                    ),

                    const SizedBox(height: 16),

                    // ── 5-Day Forecast Pills ──
                    ClayDailyForecastPills(
                      dailyList: data.daily,
                      palette: palette,
                      onDayTap: (day) => DailyDetailModal.show(
                          context, day, settingsState.temperatureUnit),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildEmptyState(WeatherThemePalette palette) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 32),
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: palette.cardBackground,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: palette.cardShadowColor,
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: palette.iconCircleTint,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.analytics_outlined,
                size: 36, color: palette.primaryAccent),
          ),
          const SizedBox(height: 20),
          Text(
            'Data Belum Tersedia',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: palette.textPrimaryOnCard,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Silakan muat data cuaca pada halaman utama terlebih dahulu.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: palette.textSecondaryOnCard,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPeriodSelectorCard(WeatherThemePalette palette) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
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
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: palette.iconCircleTint,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.access_time_rounded,
                size: 18, color: palette.primaryAccent),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'RENTANG WAKTU',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
                color: palette.textSecondaryOnCard,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: palette.pillInactiveBackground,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                _buildPeriodButton('12J', 12, palette),
                _buildPeriodButton('24J', 24, palette),
                _buildPeriodButton('48J', 48, palette),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChartCard({
    required WeatherThemePalette palette,
    required IconData icon,
    Color? iconColor,
    required String title,
    String? subtitle,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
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
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: palette.iconCircleTint,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  size: 18,
                  color: iconColor ?? palette.primaryAccent,
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                      color: palette.textSecondaryOnCard,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 11,
                        color:
                            palette.textSecondaryOnCard.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),
          child,
        ],
      ),
    );
  }

  Widget _buildPeriodButton(
      String label, int hours, WeatherThemePalette palette) {
    final isSelected = _selectedHours == hours;
    return GestureDetector(
      onTap: () => setState(() => _selectedHours = hours),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? palette.primaryAccent : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: palette.primaryAccent.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  )
                ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? Colors.white : palette.textSecondaryOnCard,
          ),
        ),
      ),
    );
  }
}
