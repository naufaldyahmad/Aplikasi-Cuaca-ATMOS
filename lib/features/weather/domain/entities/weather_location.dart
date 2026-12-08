/// Domain Entity for Weather Location (City/Coordinates)
class WeatherLocation {
  final int id;
  final String name;
  final double latitude;
  final double longitude;
  final String country;
  final String admin1; // Province / State
  final bool isCurrentLocation;

  const WeatherLocation({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
    this.country = '',
    this.admin1 = '',
    this.isCurrentLocation = false,
  });

  String get displayName {
    if (admin1.isNotEmpty && country.isNotEmpty) {
      return '$name, $admin1, $country';
    } else if (country.isNotEmpty) {
      return '$name, $country';
    }
    return name;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'latitude': latitude,
      'longitude': longitude,
      'country': country,
      'admin1': admin1,
      'isCurrentLocation': isCurrentLocation,
    };
  }

  factory WeatherLocation.fromJson(Map<String, dynamic> json) {
    return WeatherLocation(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name'] as String? ?? 'Unknown',
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
      country: json['country'] as String? ?? '',
      admin1: json['admin1'] as String? ?? '',
      isCurrentLocation: json['isCurrentLocation'] as bool? ?? false,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WeatherLocation &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          latitude == other.latitude &&
          longitude == other.longitude;

  @override
  int get hashCode => id.hashCode ^ latitude.hashCode ^ longitude.hashCode;
}
