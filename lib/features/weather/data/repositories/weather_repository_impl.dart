import '../../../../core/constants/api_constants.dart';
import '../../domain/entities/weather_data.dart';
import '../../domain/entities/weather_location.dart';
import '../../domain/repositories/weather_repository.dart';
import '../datasources/weather_local_datasource.dart';
import '../datasources/weather_remote_datasource.dart';

class WeatherRepositoryImpl implements WeatherRepository {
  final WeatherRemoteDataSource remoteDataSource;
  final WeatherLocalDataSource localDataSource;

  WeatherRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<WeatherData> getWeatherData({
    required WeatherLocation location,
    bool forceRefresh = false,
  }) async {
    // 1. Check local cache if not forcing refresh
    if (!forceRefresh) {
      final cached = await localDataSource.getCachedWeather(location);
      if (cached != null) {
        final age = DateTime.now().difference(cached.updatedAt);
        if (age < ApiConstants.cacheValidityDuration) {
          return cached;
        }
      }
    }

    // 2. Fetch fresh data from remote API
    try {
      final fresh = await remoteDataSource.fetchWeather(location: location);
      // Persist to local cache
      await localDataSource.cacheWeather(fresh);
      await localDataSource.saveLastSelectedLocation(location);
      return fresh;
    } catch (e) {
      // 3. Fallback to cached data even if expired upon network error
      final fallbackCache = await localDataSource.getCachedWeather(location);
      if (fallbackCache != null) {
        return fallbackCache.copyWith(isFromCache: true);
      }
      rethrow;
    }
  }

  @override
  Future<List<WeatherLocation>> searchLocations(String query) async {
    if (query.trim().isEmpty) return [];
    return await remoteDataSource.searchLocations(query: query.trim());
  }

  @override
  Future<List<WeatherLocation>> getFavoriteLocations() async {
    return await localDataSource.getFavoriteLocations();
  }

  @override
  Future<void> addFavoriteLocation(WeatherLocation location) async {
    final list = await localDataSource.getFavoriteLocations();
    final exists = list.any((item) =>
        (item.latitude - location.latitude).abs() < 0.01 &&
        (item.longitude - location.longitude).abs() < 0.01);
    if (!exists) {
      final updated = List<WeatherLocation>.from(list)..add(location);
      await localDataSource.saveFavoriteLocations(updated);
    }
  }

  @override
  Future<void> removeFavoriteLocation(WeatherLocation location) async {
    final list = await localDataSource.getFavoriteLocations();
    final updated = list
        .where((item) =>
            (item.latitude - location.latitude).abs() >= 0.01 ||
            (item.longitude - location.longitude).abs() >= 0.01)
        .toList();
    await localDataSource.saveFavoriteLocations(updated);
  }

  @override
  Future<bool> isLocationFavorite(WeatherLocation location) async {
    final list = await localDataSource.getFavoriteLocations();
    return list.any((item) =>
        (item.latitude - location.latitude).abs() < 0.01 &&
        (item.longitude - location.longitude).abs() < 0.01);
  }

  @override
  Future<void> clearCache() async {
    await localDataSource.clearAllWeatherCache();
  }
}
