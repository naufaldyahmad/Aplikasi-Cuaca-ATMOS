import 'package:atmos/features/weather/domain/entities/hourly_forecast.dart';

class HourlyForecastModel extends HourlyForecast {
  const HourlyForecastModel({
    required super.time,
    required super.temperature,
    required super.apparentTemperature,
    required super.relativeHumidity,
    required super.precipitationProbability,
    required super.precipitation,
    required super.weatherCode,
    required super.windSpeed,
    required super.uvIndex,
  });

  static List<HourlyForecastModel> fromOpenMeteoJson(Map<String, dynamic> json) {
    final times = (json['time'] as List<dynamic>?) ?? [];
    final temps = (json['temperature_2m'] as List<dynamic>?) ?? [];
    final apparentTemps = (json['apparent_temperature'] as List<dynamic>?) ?? [];
    final humidities = (json['relative_humidity_2m'] as List<dynamic>?) ?? [];
    final rainProbs = (json['precipitation_probability'] as List<dynamic>?) ?? [];
    final precipitations = (json['precipitation'] as List<dynamic>?) ?? [];
    final codes = (json['weather_code'] as List<dynamic>?) ?? [];
    final windSpeeds = (json['wind_speed_10m'] as List<dynamic>?) ?? [];
    final uvIndices = (json['uv_index'] as List<dynamic>?) ?? [];

    final list = <HourlyForecastModel>[];
    final length = times.length;

    for (var i = 0; i < length; i++) {
      try {
        final timeStr = times[i].toString();
        list.add(
          HourlyForecastModel(
            time: DateTime.parse(timeStr),
            temperature: i < temps.length ? (temps[i] as num).toDouble() : 0.0,
            apparentTemperature: i < apparentTemps.length ? (apparentTemps[i] as num).toDouble() : 0.0,
            relativeHumidity: i < humidities.length ? (humidities[i] as num).toInt() : 0,
            precipitationProbability: i < rainProbs.length ? (rainProbs[i] as num).toInt() : 0,
            precipitation: i < precipitations.length ? (precipitations[i] as num).toDouble() : 0.0,
            weatherCode: i < codes.length ? (codes[i] as num).toInt() : 0,
            windSpeed: i < windSpeeds.length ? (windSpeeds[i] as num).toDouble() : 0.0,
            uvIndex: i < uvIndices.length ? (uvIndices[i] as num).toDouble() : 0.0,
          ),
        );
      } catch (_) {
        // Safe item skip if corrupt
      }
    }

    return list;
  }
}
