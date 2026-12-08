import 'package:flutter/material.dart';
import '../../../../theme/weather_theme_palette.dart';
import '../../domain/entities/current_weather.dart';
import '../../domain/entities/daily_forecast.dart';

/// Two-column detail insight cards matching the reference image:
/// - Left: UV Index with dot indicator + Rain Probability with recommendation badge
/// - Right: Rain beaker gauge (in rain) OR Sensory metrics (Feels like, Cloud cover, Visibility)
class ClayDetailCards extends StatelessWidget {
  final CurrentWeather current;
  final DailyForecast? todayDaily;
  final WeatherThemePalette palette;

  const ClayDetailCards({
    super.key,
    required this.current,
    this.todayDaily,
    required this.palette,
  });

  @override
  Widget build(BuildContext context) {
    final isRain = (current.weatherCode >= 51 && current.weatherCode <= 82) || current.precipitation > 0;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Left Card: UV Index & Rain Chance
          Expanded(
            child: _buildLeftCard(context),
          ),
          const SizedBox(width: 14),
          // Right Card: Rain beaker OR Atmospheric details
          Expanded(
            child: isRain ? _buildRainGaugeCard(context) : _buildAtmosphericCard(context),
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------
  // LEFT CARD: UV INDEX & RAIN CHANCE
  // -------------------------------------------------------------
  Widget _buildLeftCard(BuildContext context) {
    final uv = todayDaily != null ? todayDaily!.uvIndexMax : 5.0;
    final rainProb = todayDaily != null ? todayDaily!.precipitationProbabilityMax : 0;

    String recommendation;
    if (rainProb > 50 || current.precipitation > 0) {
      recommendation = 'Disarankan membawa payung';
    } else if (uv > 6) {
      recommendation = 'Gunakan tabir surya di luar';
    } else {
      recommendation = 'Cuaca cerah & nyaman';
    }

    return Container(
      padding: const EdgeInsets.all(16),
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
          // UV Index title & value
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Indeks UV',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: palette.textSecondaryOnCard,
                ),
              ),
              Text(
                uv.toStringAsFixed(0),
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: palette.textPrimaryOnCard,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // 10-Dot UV level indicator (matching reference image)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(10, (index) {
              final isActive = index < uv.clamp(0, 10).toInt();
              return Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isActive
                      ? (uv > 7 ? const Color(0xFFFF7043) : palette.primaryAccent)
                      : const Color(0xFFE8EEF5),
                ),
              );
            }),
          ),

          const SizedBox(height: 14),

          // Rain probability & recommendation
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Peluang Hujan',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: palette.textSecondaryOnCard,
                ),
              ),
              Text(
                '$rainProb%',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: palette.textPrimaryOnCard,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),

          // Recommendation pill
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: palette.iconCircleTint,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              recommendation,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w500,
                color: palette.primaryAccent,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------
  // RIGHT CARD A: RAIN GAUGE & CONTINUOUS RAIN (Rainy condition)
  // -------------------------------------------------------------
  Widget _buildRainGaugeCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Beaker mini illustration
              Container(
                width: 22,
                height: 48,
                decoration: BoxDecoration(
                  border: Border.all(color: palette.primaryAccent, width: 1.5),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Container(
                      height: 28,
                      decoration: BoxDecoration(
                        color: palette.primaryAccent.withValues(alpha: 0.6),
                        borderRadius: const BorderRadius.only(
                          bottomLeft: Radius.circular(4),
                          bottomRight: Radius.circular(4),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Curah Hujan',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                        color: palette.textSecondaryOnCard,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${current.precipitation.toStringAsFixed(1)} mm/h',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: palette.textPrimaryOnCard,
                      ),
                    ),
                    Text(
                      current.precipitation > 5 ? 'Hujan Lebat' : 'Hujan Ringan',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: palette.primaryAccent,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // Visibility slider bar
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Visibilitas',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                  color: palette.textSecondaryOnCard,
                ),
              ),
              Text(
                '8~10 km',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: palette.textPrimaryOnCard,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: 0.8,
              backgroundColor: const Color(0xFFE8EEF5),
              valueColor: AlwaysStoppedAnimation<Color>(palette.primaryAccent),
              minHeight: 5,
            ),
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------
  // RIGHT CARD B: ATMOSPHERIC DETAILS (Sensory / Cloud / Feels Like)
  // -------------------------------------------------------------
  Widget _buildAtmosphericCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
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
              Icon(Icons.thermostat_rounded, size: 16, color: palette.primaryAccent),
              const SizedBox(width: 4),
              Text(
                'Sensasi Suhu',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: palette.textSecondaryOnCard,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${current.apparentTemperature.toStringAsFixed(0)}°',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: palette.textPrimaryOnCard,
            ),
          ),
          const SizedBox(height: 8),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Tutupan Awan',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: palette.textSecondaryOnCard,
                ),
              ),
              Text(
                '${current.cloudCover}%',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: palette.textPrimaryOnCard,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: (current.cloudCover / 100).clamp(0.05, 1.0),
              backgroundColor: const Color(0xFFE8EEF5),
              valueColor: AlwaysStoppedAnimation<Color>(palette.primaryAccent),
              minHeight: 5,
            ),
          ),
        ],
      ),
    );
  }
}
