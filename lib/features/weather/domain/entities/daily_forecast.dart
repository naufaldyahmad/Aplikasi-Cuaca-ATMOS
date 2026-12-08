/// Domain Entity for Daily Forecast
class DailyForecast {
  final DateTime date;
  final int weatherCode;
  final double maxTemperature;
  final double minTemperature;
  final String sunrise;
  final String sunset;
  final int precipitationProbabilityMax;
  final double precipitationSum;
  final double uvIndexMax;

  const DailyForecast({
    required this.date,
    required this.weatherCode,
    required this.maxTemperature,
    required this.minTemperature,
    required this.sunrise,
    required this.sunset,
    required this.precipitationProbabilityMax,
    required this.precipitationSum,
    required this.uvIndexMax,
  });

  Map<String, dynamic> toJson() {
    return {
      'date': date.toIso8601String(),
      'weatherCode': weatherCode,
      'maxTemperature': maxTemperature,
      'minTemperature': minTemperature,
      'sunrise': sunrise,
      'sunset': sunset,
      'precipitationProbabilityMax': precipitationProbabilityMax,
      'precipitationSum': precipitationSum,
      'uvIndexMax': uvIndexMax,
    };
  }

  factory DailyForecast.fromJson(Map<String, dynamic> json) {
    return DailyForecast(
      date: json['date'] != null ? DateTime.parse(json['date']) : DateTime.now(),
      weatherCode: (json['weatherCode'] as num?)?.toInt() ?? 0,
      maxTemperature: (json['maxTemperature'] as num?)?.toDouble() ?? 0.0,
      minTemperature: (json['minTemperature'] as num?)?.toDouble() ?? 0.0,
      sunrise: json['sunrise'] as String? ?? '',
      sunset: json['sunset'] as String? ?? '',
      precipitationProbabilityMax: (json['precipitationProbabilityMax'] as num?)?.toInt() ?? 0,
      precipitationSum: (json['precipitationSum'] as num?)?.toDouble() ?? 0.0,
      uvIndexMax: (json['uvIndexMax'] as num?)?.toDouble() ?? 0.0,
    );
  }
}
