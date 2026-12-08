import 'current_weather.dart';
import 'hourly_forecast.dart';
import 'daily_forecast.dart';
import 'weather_location.dart';

/// Aggregated Weather entity representing complete weather data for a location
class WeatherData {
  final WeatherLocation location;
  final CurrentWeather current;
  final List<HourlyForecast> hourly;
  final List<DailyForecast> daily;
  final DateTime updatedAt;
  final bool isFromCache;

  const WeatherData({
    required this.location,
    required this.current,
    required this.hourly,
    required this.daily,
    required this.updatedAt,
    this.isFromCache = false,
  });

  WeatherData copyWith({
    WeatherLocation? location,
    CurrentWeather? current,
    List<HourlyForecast>? hourly,
    List<DailyForecast>? daily,
    DateTime? updatedAt,
    bool? isFromCache,
  }) {
    return WeatherData(
      location: location ?? this.location,
      current: current ?? this.current,
      hourly: hourly ?? this.hourly,
      daily: daily ?? this.daily,
      updatedAt: updatedAt ?? this.updatedAt,
      isFromCache: isFromCache ?? this.isFromCache,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'location': location.toJson(),
      'current': current.toJson(),
      'hourly': hourly.map((h) => h.toJson()).toList(),
      'daily': daily.map((d) => d.toJson()).toList(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory WeatherData.fromJson(Map<String, dynamic> json) {
    return WeatherData(
      location: WeatherLocation.fromJson(json['location'] as Map<String, dynamic>),
      current: CurrentWeather.fromJson(json['current'] as Map<String, dynamic>),
      hourly: (json['hourly'] as List<dynamic>)
          .map((item) => HourlyForecast.fromJson(item as Map<String, dynamic>))
          .toList(),
      daily: (json['daily'] as List<dynamic>)
          .map((item) => DailyForecast.fromJson(item as Map<String, dynamic>))
          .toList(),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      isFromCache: true,
    );
  }
}
