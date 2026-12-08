import 'package:flutter/material.dart';
import '../entities/current_weather.dart';
import '../entities/hourly_forecast.dart';
import '../entities/weather_insight.dart';

/// Business rule generator for practical, deterministic smart weather insights
class GenerateWeatherInsights {
  List<WeatherInsight> execute({
    required CurrentWeather current,
    required List<HourlyForecast> nextHours,
  }) {
    final insights = <WeatherInsight>[];

    // 1. Rain & Umbrella rule: High precipitation or rain probability in next 6 hours
    final maxRainProbNext6h = nextHours.take(6).fold<int>(
          0,
          (max, h) => h.precipitationProbability > max ? h.precipitationProbability : max,
        );

    if (current.weatherCode >= 51 && current.weatherCode <= 65) {
      insights.add(
        const WeatherInsight(
          title: 'Hujan Sedang Berlangsung',
          message: 'Bawa payung atau jas hujan jika hendak beraktivitas di luar ruangan.',
          icon: Icons.umbrella_rounded,
          type: InsightType.warning,
        ),
      );
    } else if (maxRainProbNext6h >= 50) {
      insights.add(
        WeatherInsight(
          title: 'Peluang Hujan Tinggi ($maxRainProbNext6h%)',
          message: 'Potensi hujan dalam beberapa jam ke depan. Sangat disarankan membawa payung.',
          icon: Icons.umbrella_rounded,
          type: InsightType.warning,
        ),
      );
    }

    // 2. UV Index rule
    final maxUvNextHours = nextHours.take(6).fold<double>(
          0.0,
          (max, h) => h.uvIndex > max ? h.uvIndex : max,
        );
    if (maxUvNextHours >= 6.0) {
      insights.add(
        WeatherInsight(
          title: 'Indeks UV Sangat Tinggi (${maxUvNextHours.toStringAsFixed(1)})',
          message: 'Gunakan tabir surya (sunscreen), kacamata hitam, atau pelindung kepala saat di bawah terik matahari.',
          icon: Icons.wb_sunny_rounded,
          type: InsightType.warning,
        ),
      );
    }

    // 3. High Wind speed rule (> 25 km/h)
    if (current.windSpeed >= 25.0) {
      insights.add(
        WeatherInsight(
          title: 'Angin Cukup Kencang (${current.windSpeed.toStringAsFixed(1)} km/h)',
          message: 'Berhati-hati saat berkendara motor atau beraktivitas di dekat pohon tinggi.',
          icon: Icons.air_rounded,
          type: InsightType.info,
        ),
      );
    }

    // 4. Extreme Heat or Extreme Cold
    if (current.apparentTemperature >= 34.0) {
      insights.add(
        WeatherInsight(
          title: 'Suhu Terasa Terik (${current.apparentTemperature.round()}°C)',
          message: 'Pastikan minum air yang cukup untuk mencegah dehidrasi.',
          icon: Icons.local_drink_rounded,
          type: InsightType.recommendation,
        ),
      );
    } else if (current.temperature <= 16.0) {
      insights.add(
        WeatherInsight(
          title: 'Suhu Cukup Dingin (${current.temperature.round()}°C)',
          message: 'Kenakan jaket atau pakaian hangat saat bepergian ke luar.',
          icon: Icons.ac_unit_rounded,
          type: InsightType.recommendation,
        ),
      );
    }

    // 5. Pleasant / Favorable outdoor conditions
    if (insights.isEmpty) {
      if (current.weatherCode <= 2 && current.temperature >= 22 && current.temperature <= 31) {
        insights.add(
          const WeatherInsight(
            title: 'Kondisi Cuaca Nyaman',
            message: 'Cuaca relatif cerah dan bersahabat untuk aktivitas luar ruangan maupun olahraga.',
            icon: Icons.sentiment_very_satisfied_rounded,
            type: InsightType.recommendation,
          ),
        );
      } else {
        insights.add(
          const WeatherInsight(
            title: 'Kondisi Stabil',
            message: 'Tidak ada peringatan cuaca khusus untuk saat ini.',
            icon: Icons.info_outline_rounded,
            type: InsightType.info,
          ),
        );
      }
    }

    // Return at most 2 or 3 insights to prevent visual clutter
    return insights.take(2).toList();
  }
}
