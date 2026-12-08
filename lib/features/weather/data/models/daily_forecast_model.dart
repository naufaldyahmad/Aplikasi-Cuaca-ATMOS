import 'package:atmos/features/weather/domain/entities/daily_forecast.dart';

class DailyForecastModel extends DailyForecast {
  const DailyForecastModel({
    required super.date,
    required super.weatherCode,
    required super.maxTemperature,
    required super.minTemperature,
    required super.sunrise,
    required super.sunset,
    required super.precipitationProbabilityMax,
    required super.precipitationSum,
    required super.uvIndexMax,
  });

  static List<DailyForecastModel> fromOpenMeteoJson(Map<String, dynamic> json) {
    final dates = (json['time'] as List<dynamic>?) ?? [];
    final codes = (json['weather_code'] as List<dynamic>?) ?? [];
    final maxTemps = (json['temperature_2m_max'] as List<dynamic>?) ?? [];
    final minTemps = (json['temperature_2m_min'] as List<dynamic>?) ?? [];
    final sunrises = (json['sunrise'] as List<dynamic>?) ?? [];
    final sunsets = (json['sunset'] as List<dynamic>?) ?? [];
    final rainMaxs = (json['precipitation_probability_max'] as List<dynamic>?) ?? [];
    final rainSums = (json['precipitation_sum'] as List<dynamic>?) ?? [];
    final uvMaxs = (json['uv_index_max'] as List<dynamic>?) ?? [];

    final list = <DailyForecastModel>[];
    final length = dates.length;

    for (var i = 0; i < length; i++) {
      try {
        final dateStr = dates[i].toString();
        list.add(
          DailyForecastModel(
            date: DateTime.parse(dateStr),
            weatherCode: i < codes.length ? (codes[i] as num).toInt() : 0,
            maxTemperature: i < maxTemps.length ? (maxTemps[i] as num).toDouble() : 0.0,
            minTemperature: i < minTemps.length ? (minTemps[i] as num).toDouble() : 0.0,
            sunrise: i < sunrises.length ? sunrises[i].toString() : '',
            sunset: i < sunsets.length ? sunsets[i].toString() : '',
            precipitationProbabilityMax: i < rainMaxs.length ? (rainMaxs[i] as num).toInt() : 0,
            precipitationSum: i < rainSums.length ? (rainSums[i] as num).toDouble() : 0.0,
            uvIndexMax: i < uvMaxs.length ? (uvMaxs[i] as num).toDouble() : 0.0,
          ),
        );
      } catch (_) {
        // Safe item skip
      }
    }

    return list;
  }
}
