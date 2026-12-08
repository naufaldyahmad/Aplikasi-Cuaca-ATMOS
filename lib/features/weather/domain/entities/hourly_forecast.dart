/// Domain Entity for Hourly Forecast
class HourlyForecast {
  final DateTime time;
  final double temperature;
  final double apparentTemperature;
  final int relativeHumidity;
  final int precipitationProbability;
  final double precipitation;
  final int weatherCode;
  final double windSpeed;
  final double uvIndex;

  const HourlyForecast({
    required this.time,
    required this.temperature,
    required this.apparentTemperature,
    required this.relativeHumidity,
    required this.precipitationProbability,
    required this.precipitation,
    required this.weatherCode,
    required this.windSpeed,
    required this.uvIndex,
  });

  Map<String, dynamic> toJson() {
    return {
      'time': time.toIso8601String(),
      'temperature': temperature,
      'apparentTemperature': apparentTemperature,
      'relativeHumidity': relativeHumidity,
      'precipitationProbability': precipitationProbability,
      'precipitation': precipitation,
      'weatherCode': weatherCode,
      'windSpeed': windSpeed,
      'uvIndex': uvIndex,
    };
  }

  factory HourlyForecast.fromJson(Map<String, dynamic> json) {
    return HourlyForecast(
      time: json['time'] != null ? DateTime.parse(json['time']) : DateTime.now(),
      temperature: (json['temperature'] as num?)?.toDouble() ?? 0.0,
      apparentTemperature: (json['apparentTemperature'] as num?)?.toDouble() ?? 0.0,
      relativeHumidity: (json['relativeHumidity'] as num?)?.toInt() ?? 0,
      precipitationProbability: (json['precipitationProbability'] as num?)?.toInt() ?? 0,
      precipitation: (json['precipitation'] as num?)?.toDouble() ?? 0.0,
      weatherCode: (json['weatherCode'] as num?)?.toInt() ?? 0,
      windSpeed: (json['windSpeed'] as num?)?.toDouble() ?? 0.0,
      uvIndex: (json['uvIndex'] as num?)?.toDouble() ?? 0.0,
    );
  }
}
