/// Domain Entity for Current Weather condition
class CurrentWeather {
  final double temperature;
  final double apparentTemperature;
  final int relativeHumidity;
  final bool isDay;
  final double precipitation;
  final double rain;
  final int weatherCode;
  final int cloudCover;
  final double windSpeed;
  final int windDirection;
  final DateTime time;

  const CurrentWeather({
    required this.temperature,
    required this.apparentTemperature,
    required this.relativeHumidity,
    required this.isDay,
    required this.precipitation,
    required this.rain,
    required this.weatherCode,
    required this.cloudCover,
    required this.windSpeed,
    required this.windDirection,
    required this.time,
  });

  Map<String, dynamic> toJson() {
    return {
      'temperature': temperature,
      'apparentTemperature': apparentTemperature,
      'relativeHumidity': relativeHumidity,
      'isDay': isDay,
      'precipitation': precipitation,
      'rain': rain,
      'weatherCode': weatherCode,
      'cloudCover': cloudCover,
      'windSpeed': windSpeed,
      'windDirection': windDirection,
      'time': time.toIso8601String(),
    };
  }

  factory CurrentWeather.fromJson(Map<String, dynamic> json) {
    return CurrentWeather(
      temperature: (json['temperature'] as num?)?.toDouble() ?? 0.0,
      apparentTemperature: (json['apparentTemperature'] as num?)?.toDouble() ?? 0.0,
      relativeHumidity: (json['relativeHumidity'] as num?)?.toInt() ?? 0,
      isDay: json['isDay'] as bool? ?? true,
      precipitation: (json['precipitation'] as num?)?.toDouble() ?? 0.0,
      rain: (json['rain'] as num?)?.toDouble() ?? 0.0,
      weatherCode: (json['weatherCode'] as num?)?.toInt() ?? 0,
      cloudCover: (json['cloudCover'] as num?)?.toInt() ?? 0,
      windSpeed: (json['windSpeed'] as num?)?.toDouble() ?? 0.0,
      windDirection: (json['windDirection'] as num?)?.toInt() ?? 0,
      time: json['time'] != null ? DateTime.parse(json['time']) : DateTime.now(),
    );
  }
}
