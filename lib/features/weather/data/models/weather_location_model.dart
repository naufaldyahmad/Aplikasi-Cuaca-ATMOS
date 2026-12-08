import 'package:atmos/features/weather/domain/entities/weather_location.dart';

class WeatherLocationModel extends WeatherLocation {
  const WeatherLocationModel({
    required super.id,
    required super.name,
    required super.latitude,
    required super.longitude,
    super.country,
    super.admin1,
    super.isCurrentLocation,
  });

  factory WeatherLocationModel.fromGeocodingJson(Map<String, dynamic> json) {
    return WeatherLocationModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name'] as String? ?? '',
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
      country: json['country'] as String? ?? '',
      admin1: json['admin1'] as String? ?? '',
      isCurrentLocation: false,
    );
  }
}
