import '../entities/weather_data.dart';
import '../entities/weather_location.dart';

/// Contract defining weather operations in the domain layer
abstract class WeatherRepository {
  /// Fetches weather data for specified coordinates with caching fallback
  Future<WeatherData> getWeatherData({
    required WeatherLocation location,
    bool forceRefresh = false,
  });

  /// Searches for cities matching query via Geocoding API
  Future<List<WeatherLocation>> searchLocations(String query);

  /// Retrieves list of saved favorite locations
  Future<List<WeatherLocation>> getFavoriteLocations();

  /// Adds a location to favorites
  Future<void> addFavoriteLocation(WeatherLocation location);

  /// Removes a location from favorites
  Future<void> removeFavoriteLocation(WeatherLocation location);

  /// Checks if location is already bookmarked
  Future<bool> isLocationFavorite(WeatherLocation location);

  /// Clears stored weather cache
  Future<void> clearCache();
}
