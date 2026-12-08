import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/entities/weather_data.dart';
import '../../domain/entities/weather_location.dart';

abstract class WeatherLocalDataSource {
  Future<WeatherData?> getCachedWeather(WeatherLocation location);
  Future<void> cacheWeather(WeatherData data);
  Future<List<WeatherLocation>> getFavoriteLocations();
  Future<void> saveFavoriteLocations(List<WeatherLocation> locations);
  Future<WeatherLocation?> getLastSelectedLocation();
  Future<void> saveLastSelectedLocation(WeatherLocation location);
  Future<void> clearAllWeatherCache();
}

class WeatherLocalDataSourceImpl implements WeatherLocalDataSource {
  final SharedPreferences sharedPreferences;

  WeatherLocalDataSourceImpl({required this.sharedPreferences});

  static const String _prefixCache = 'weather_cache_';
  static const String _keyFavorites = 'favorite_locations';
  static const String _keyLastLocation = 'last_selected_location';

  String _cacheKey(double lat, double lon) =>
      '$_prefixCache${lat.toStringAsFixed(2)}_${lon.toStringAsFixed(2)}';

  @override
  Future<WeatherData?> getCachedWeather(WeatherLocation location) async {
    final rawJson = sharedPreferences.getString(_cacheKey(location.latitude, location.longitude));
    if (rawJson == null) return null;
    try {
      final map = jsonDecode(rawJson) as Map<String, dynamic>;
      return WeatherData.fromJson(map);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> cacheWeather(WeatherData data) async {
    final raw = jsonEncode(data.toJson());
    await sharedPreferences.setString(
      _cacheKey(data.location.latitude, data.location.longitude),
      raw,
    );
  }

  @override
  Future<List<WeatherLocation>> getFavoriteLocations() async {
    final rawList = sharedPreferences.getStringList(_keyFavorites);
    if (rawList == null) return [];
    final locations = <WeatherLocation>[];
    for (final str in rawList) {
      try {
        locations.add(WeatherLocation.fromJson(jsonDecode(str) as Map<String, dynamic>));
      } catch (_) {}
    }
    return locations;
  }

  @override
  Future<void> saveFavoriteLocations(List<WeatherLocation> locations) async {
    final rawList = locations.map((loc) => jsonEncode(loc.toJson())).toList();
    await sharedPreferences.setStringList(_keyFavorites, rawList);
  }

  @override
  Future<WeatherLocation?> getLastSelectedLocation() async {
    final raw = sharedPreferences.getString(_keyLastLocation);
    if (raw == null) return null;
    try {
      return WeatherLocation.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> saveLastSelectedLocation(WeatherLocation location) async {
    await sharedPreferences.setString(_keyLastLocation, jsonEncode(location.toJson()));
  }

  @override
  Future<void> clearAllWeatherCache() async {
    final keys = sharedPreferences.getKeys();
    for (final key in keys) {
      if (key.startsWith(_prefixCache)) {
        await sharedPreferences.remove(key);
      }
    }
  }
}
