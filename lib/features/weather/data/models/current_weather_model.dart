import 'package:atmos/features/weather/domain/entities/current_weather.dart';

class CurrentWeatherModel extends CurrentWeather {
  const CurrentWeatherModel({
    required super.temperature,
    required super.apparentTemperature,
    required super.relativeHumidity,
    required super.isDay,
    required super.precipitation,
    required super.rain,
    required super.weatherCode,
    required super.cloudCover,
    required super.windSpeed,
    required super.windDirection,
    required super.time,
  });

  factory CurrentWeatherModel.fromOpenMeteoJson(Map<String, dynamic> json) {
    return CurrentWeatherModel(
      temperature: (json['temperature_2m'] as num?)?.toDouble() ?? 0.0,
      apparentTemperature: (json['apparent_temperature'] as num?)?.toDouble() ?? 0.0,
      relativeHumidity: (json['relative_humidity_2m'] as num?)?.toInt() ?? 0,
      isDay: (json['is_day'] as num?)?.toInt() == 1,
      precipitation: (json['precipitation'] as num?)?.toDouble() ?? 0.0,
      rain: (json['rain'] as num?)?.toDouble() ?? 0.0,
      weatherCode: (json['weather_code'] as num?)?.toInt() ?? 0,
      cloudCover: (json['cloud_cover'] as num?)?.toInt() ?? 0,
      windSpeed: (json['wind_speed_10m'] as num?)?.toDouble() ?? 0.0,
      windDirection: (json['wind_direction_10m'] as num?)?.toInt() ?? 0,
      time: json['time'] != null ? DateTime.parse(json['time']) : DateTime.now(),
    );
  }
}
