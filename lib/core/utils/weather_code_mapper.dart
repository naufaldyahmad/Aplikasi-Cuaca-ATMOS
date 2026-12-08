import 'package:flutter/material.dart';

/// Data class representing weather condition info mapped from WMO codes
class WeatherConditionInfo {
  final String label;
  final IconData icon;
  final String assetName;

  const WeatherConditionInfo({
    required this.label,
    required this.icon,
    required this.assetName,
  });
}

/// Utility for translating WMO Weather Codes (0-99) into human-readable text and icons
class WeatherCodeMapper {
  WeatherCodeMapper._();

  static WeatherConditionInfo getCondition(int code, {bool isDay = true}) {
    switch (code) {
      case 0:
        return WeatherConditionInfo(
          label: isDay ? 'Cerah' : 'Cerah Berbintang',
          icon: isDay ? Icons.wb_sunny_rounded : Icons.nights_stay_rounded,
          assetName: 'clear',
        );
      case 1:
        return WeatherConditionInfo(
          label: isDay ? 'Cerah Sebagian' : 'Sebagian Berawan',
          icon: isDay ? Icons.wb_cloudy_rounded : Icons.cloud_queue_rounded,
          assetName: 'mostly_clear',
        );
      case 2:
        return WeatherConditionInfo(
          label: 'Sebagian Berawan',
          icon: Icons.cloud_outlined,
          assetName: 'partly_cloudy',
        );
      case 3:
        return WeatherConditionInfo(
          label: 'Berawan Mendung',
          icon: Icons.cloud_rounded,
          assetName: 'overcast',
        );
      case 45:
      case 48:
        return WeatherConditionInfo(
          label: 'Berkabut',
          icon: Icons.cloud_circle_rounded,
          assetName: 'fog',
        );
      case 51:
      case 53:
      case 55:
        return WeatherConditionInfo(
          label: 'Gerimis Ringan',
          icon: Icons.grain_rounded,
          assetName: 'drizzle',
        );
      case 61:
        return WeatherConditionInfo(
          label: 'Hujan Ringan',
          icon: Icons.water_drop_outlined,
          assetName: 'slight_rain',
        );
      case 63:
        return WeatherConditionInfo(
          label: 'Hujan Sedang',
          icon: Icons.water_drop_rounded,
          assetName: 'moderate_rain',
        );
      case 65:
        return WeatherConditionInfo(
          label: 'Hujan Lebat',
          icon: Icons.umbrella_rounded,
          assetName: 'heavy_rain',
        );
      case 71:
      case 73:
      case 75:
        return WeatherConditionInfo(
          label: 'Hujan Salju',
          icon: Icons.ac_unit_rounded,
          assetName: 'snow',
        );
      case 80:
      case 81:
      case 82:
        return WeatherConditionInfo(
          label: 'Hujan Deras Lokal',
          icon: Icons.waves_rounded,
          assetName: 'rain_showers',
        );
      case 95:
        return WeatherConditionInfo(
          label: 'Badai Petir',
          icon: Icons.thunderstorm_rounded,
          assetName: 'thunderstorm',
        );
      case 96:
      case 99:
        return WeatherConditionInfo(
          label: 'Badai Petir & Hujan Es',
          icon: Icons.flash_on_rounded,
          assetName: 'thunderstorm_hail',
        );
      default:
        return WeatherConditionInfo(
          label: 'Cerah Berawan',
          icon: isDay ? Icons.wb_sunny_rounded : Icons.nightlight_round,
          assetName: 'clear',
        );
    }
  }
}
